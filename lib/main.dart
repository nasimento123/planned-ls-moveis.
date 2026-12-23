import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const MarcenariaApp());

class MarcenariaApp extends StatelessWidget {
  const MarcenariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Planned LS Móveis Sob Medida',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        useMaterial3: true,
      ),
      home: const EditorPage(),
    );
  }
}

class Panel {
  String name;
  double width, height, thickness;
  double x, y, z, rotation;
  bool isDoor;
  bool hingeLeft;
  double hingeInset;

  Panel({
    required this.name,
    required this.width,
    required this.height,
    required this.thickness,
    required this.x,
    required this.y,
    required this.z,
    this.rotation = 0,
    this.isDoor = false,
    this.hingeLeft = true,
    this.hingeInset = 90,
  });

  Panel copy() => Panel(
    name: name,
    width: width,
    height: height,
    thickness: thickness,
    x: x,
    y: y,
    z: z,
    rotation: rotation,
    isDoor: isDoor,
    hingeLeft: hingeLeft,
    hingeInset: hingeInset,
  );
}


class CutPlacement {
  final Panel panel;
  final double x, y, width, height;
  final bool rotated;
  CutPlacement(this.panel, this.x, this.y, this.width, this.height, this.rotated);
}

class CutSheet {
  final double thickness;
  final List<CutPlacement> placements = [];
  CutSheet(this.thickness);
}

class _CutRow {
  double y;
  double height;
  double usedWidth;
  _CutRow(this.y, this.height, this.usedWidth);
}

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final List<Panel> panels = [];
  int selected = -1;

  double yaw = -0.65;
  double pitch = 0.55;
  double zoom = 1;

  String mode = 'camera';

  double cabinetWidth = 800;
  double cabinetHeight = 700;
  double cabinetDepth = 450;
  double boardThickness = 18;
  int shelfCount = 2;
  double doorGap = 4;

  void changeDoorGap(double value) {
    doorGap = value;

    final doors = panels.where((p) => p.isDoor).toList();
    if (doors.length == 2) {
      final left = doors.firstWhere((p) => p.hingeLeft);
      final right = doors.firstWhere((p) => !p.hingeLeft);
      final newWidth =
          (cabinetWidth - 2 * boardThickness - doorGap) / 2;

      left.width = newWidth;
      right.width = newWidth;
      left.x = -newWidth / 2 - doorGap / 2;
      right.x = newWidth / 2 + doorGap / 2;
    }

    setState(() {});
  }

  Size canvasSize = Size.zero;

  Panel? get current =>
      selected >= 0 && selected < panels.length ? panels[selected] : null;

  void buildCabinet() {
    panels.clear();
    selected = -1;

    final t = boardThickness;
    final w = cabinetWidth;
    final h = cabinetHeight;
    final d = cabinetDepth;

    panels.addAll([
      Panel(
        name: 'Lateral esquerda',
        width: t,
        height: h,
        thickness: d,
        x: -w / 2 + t / 2,
        y: h / 2,
        z: 0,
      ),
      Panel(
        name: 'Lateral direita',
        width: t,
        height: h,
        thickness: d,
        x: w / 2 - t / 2,
        y: h / 2,
        z: 0,
      ),
      Panel(
        name: 'Tampo',
        width: w - 2 * t,
        height: t,
        thickness: d,
        x: 0,
        y: h - t / 2,
        z: 0,
      ),
      Panel(
        name: 'Base',
        width: w - 2 * t,
        height: t,
        thickness: d,
        x: 0,
        y: t / 2,
        z: 0,
      ),
      Panel(
        name: 'Fundo',
        width: w - 2 * t,
        height: h - 2 * t,
        thickness: t,
        x: 0,
        y: h / 2,
        z: -d / 2 + t / 2,
      ),
    ]);

    for (int i = 1; i <= shelfCount; i++) {
      panels.add(Panel(
        name: 'Prateleira $i',
        width: w - 2 * t,
        height: t,
        thickness: d - t,
        x: 0,
        y: t + (h - 2 * t) * i / (shelfCount + 1),
        z: t / 2,
      ));
    }

    setState(() {});
  }

  void addDoors() {
    if (panels.any((p) => p.isDoor)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Este armário já possui portas.'),
        ),
      );
      return;
    }

    final t = boardThickness;
    final doorHeight = cabinetHeight - 2 * t;
    final doorWidth =
        (cabinetWidth - 2 * t - doorGap) / 2;
    final frontZ = cabinetDepth / 2 + t / 2;

    panels.addAll([
      Panel(
        name: 'Porta esquerda',
        width: doorWidth,
        height: doorHeight,
        thickness: t,
        x: -doorWidth / 2 - doorGap / 2,
        y: cabinetHeight / 2,
        z: frontZ,
        isDoor: true,
        hingeLeft: true,
      ),
      Panel(
        name: 'Porta direita',
        width: doorWidth,
        height: doorHeight,
        thickness: t,
        x: doorWidth / 2 + doorGap / 2,
        y: cabinetHeight / 2,
        z: frontZ,
        isDoor: true,
        hingeLeft: false,
      ),
    ]);

    setState(() => selected = panels.length - 2);
  }

  void addPanel() {
    panels.add(Panel(
      name: 'Peça ${panels.length + 1}',
      width: 300,
      height: 18,
      thickness: 200,
      x: 0,
      y: 300,
      z: 0,
    ));

    setState(() => selected = panels.length - 1);
  }

  void duplicatePanel() {
    final p = current;
    if (p == null) return;

    final copy = p.copy();
    copy.name = '${p.name} cópia';
    copy.x += 60;
    copy.z += 60;

    panels.add(copy);
    setState(() => selected = panels.length - 1);
  }

  void deletePanel() {
    if (current == null) return;

    setState(() {
      panels.removeAt(selected);
      selected = -1;
    });
  }

  void changePanel(void Function(Panel p) change) {
    if (current == null) return;
    setState(() => change(current!));
  }

  Offset project(double x, double y, double z, Size size) {
    final cy = math.cos(yaw);
    final sy = math.sin(yaw);
    final cp = math.cos(pitch);
    final sp = math.sin(pitch);

    final rx = x * cy - z * sy;
    final rz = x * sy + z * cy;

    final scale = zoom * math.min(size.width, size.height) / 1000;

    return Offset(
      size.width / 2 + rx * scale,
      size.height * 0.72 + (rz * sp - y * cp) * scale,
    );
  }

  void selectAt(Offset point) {
    int nearest = -1;
    double distance = 65;

    for (int i = 0; i < panels.length; i++) {
      final p = panels[i];
      final center = project(p.x, p.y, p.z, canvasSize);
      final d = (center - point).distance;

      if (d < distance) {
        distance = d;
        nearest = i;
      }
    }

    if (nearest != -1) {
      setState(() => selected = nearest);
    }
  }

  void moveSelected(Offset delta) {
    final p = current;
    if (p == null || canvasSize == Size.zero) return;

    final scale =
        zoom * math.min(canvasSize.width, canvasSize.height) / 1000;

    final sp = math.sin(pitch);
    if (scale == 0 || sp.abs() < 0.1) return;

    final screenX = delta.dx / scale;
    final screenZ = delta.dy / (scale * sp);

    final cy = math.cos(yaw);
    final sy = math.sin(yaw);

    setState(() {
      p.x += screenX * cy + screenZ * sy;
      p.z += -screenX * sy + screenZ * cy;
    });
  }

  void handlePanStart(DragStartDetails d) {
    if (mode == 'move') {
      selectAt(d.localPosition);
    }
  }

  void handlePanUpdate(DragUpdateDetails d) {
    if (mode == 'move') {
      moveSelected(d.delta);
    } else {
      setState(() {
        yaw += d.delta.dx * 0.008;
        pitch = (pitch + d.delta.dy * 0.004).clamp(0.15, 1.35).toDouble();
      });
    }
  }

  void snapSelected() {
    final p = current;
    if (p == null) return;

    double best = 31;
    double shift = 0;
    String? axis;

    List<double> bounds(Panel q) => [
      q.x - (q.width + q.thickness) / 2,
      q.x + (q.width + q.thickness) / 2,
      q.y - q.height / 2,
      q.y + q.height / 2,
      q.z - (q.width + q.thickness) / 2,
      q.z + (q.width + q.thickness) / 2,
    ];

    bool overlap(double a, double b, double c, double d) =>
        math.min(b, d) > math.max(a, c);

    final a = bounds(p);

    for (int i = 0; i < panels.length; i++) {
      if (i == selected) continue;

      final b = bounds(panels[i]);

      void test(String ax, double amount) {
        if (amount.abs() < best) {
          best = amount.abs();
          shift = amount;
          axis = ax;
        }
      }

      if (overlap(a[2], a[3], b[2], b[3]) &&
          overlap(a[4], a[5], b[4], b[5])) {
        test('x', b[0] - a[1]);
        test('x', b[1] - a[0]);
      }

      if (overlap(a[0], a[1], b[0], b[1]) &&
          overlap(a[4], a[5], b[4], b[5])) {
        test('y', b[2] - a[3]);
        test('y', b[3] - a[2]);
      }

      if (overlap(a[0], a[1], b[0], b[1]) &&
          overlap(a[2], a[3], b[2], b[3])) {
        test('z', b[4] - a[5]);
        test('z', b[5] - a[4]);
      }
    }

    if (axis == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nenhuma peça próxima para encaixar.'),
        ),
      );
      return;
    }

    setState(() {
      if (axis == 'x') p.x += shift;
      if (axis == 'y') p.y += shift;
      if (axis == 'z') p.z += shift;
    });
  }

  Widget slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toStringAsFixed(0)} mm'),
        Slider(
          value: value.clamp(min, max).toDouble(),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }

  void showCutList() {
    final items = List<Panel>.from(panels);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Lista de corte - MDF'),
        content: SizedBox(
          width: 560,
          child: items.isEmpty
              ? const Text('Nenhuma peça cadastrada. Construa um armário ou adicione peças.')
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Peça')),
                      DataColumn(label: Text('Largura')),
                      DataColumn(label: Text('Altura')),
                      DataColumn(label: Text('Espessura')),
                    ],
                    rows: items.map((piece) => DataRow(cells: [
                      DataCell(Text(piece.name)),
                      DataCell(Text('${piece.width.toStringAsFixed(0)} mm')),
                      DataCell(Text('${piece.height.toStringAsFixed(0)} mm')),
                      DataCell(Text('${piece.thickness.toStringAsFixed(0)} mm')),
                    ])).toList(),
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  List<CutSheet> calculateCutPlan(double sheetWidth, double sheetHeight, double kerf) {
    final result = <CutSheet>[];
    final thicknesses = panels.map((p) => p.thickness).toSet().toList()..sort();

    for (final thickness in thicknesses) {
      final pieces = panels.where((p) => p.thickness == thickness).toList()
        ..sort((a, b) => (b.width * b.height).compareTo(a.width * a.height));
      final sheetsForThickness = <CutSheet>[];
      final rowsBySheet = <CutSheet, List<_CutRow>>{};

      for (final piece in pieces) {
        final w0 = piece.width + kerf;
        final h0 = piece.height + kerf;
        bool placed = false;

        for (final sheet in sheetsForThickness) {
          final rows = rowsBySheet[sheet]!;
          for (final row in rows) {
            for (final rotated in [false, true]) {
              final w = rotated ? h0 : w0;
              final h = rotated ? w0 : h0;
              if (h <= row.height && row.usedWidth + w <= sheetWidth) {
                sheet.placements.add(CutPlacement(piece, row.usedWidth, row.y, w - kerf, h - kerf, rotated));
                row.usedWidth += w;
                placed = true;
                break;
              }
            }
            if (placed) break;
          }
          if (placed) break;

          final usedHeight = rows.isEmpty ? 0.0 : rows.last.y + rows.last.height;
          for (final rotated in [false, true]) {
            final w = rotated ? h0 : w0;
            final h = rotated ? w0 : h0;
            if (w <= sheetWidth && usedHeight + h <= sheetHeight) {
              rows.add(_CutRow(usedHeight, h, w));
              sheet.placements.add(CutPlacement(piece, 0, usedHeight, w - kerf, h - kerf, rotated));
              placed = true;
              break;
            }
          }
          if (placed) break;
        }

        if (!placed) {
          final sheet = CutSheet(thickness);
          final rows = <_CutRow>[];
          sheetsForThickness.add(sheet);
          rowsBySheet[sheet] = rows;
          bool fits = false;
          for (final rotated in [false, true]) {
            final w = rotated ? h0 : w0;
            final h = rotated ? w0 : h0;
            if (w <= sheetWidth && h <= sheetHeight) {
              rows.add(_CutRow(0, h, w));
              sheet.placements.add(CutPlacement(piece, 0, 0, w - kerf, h - kerf, rotated));
              fits = true;
              break;
            }
          }
          if (!fits) {
            sheetsForThickness.remove(sheet);
          }
        }
      }
      result.addAll(sheetsForThickness);
    }
    return result;
  }

  void showCutPlan() {
    final widthController = TextEditingController(text: '2750');
    final heightController = TextEditingController(text: '1830');
    final kerfController = TextEditingController(text: '3');
    double sheetWidth = 2750;
    double sheetHeight = 1830;
    List<CutSheet> plan = calculateCutPlan(sheetWidth, sheetHeight, 3);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refreshDialog) => AlertDialog(
          title: const Text('Plano de corte das chapas'),
          content: SizedBox(
            width: math.min(MediaQuery.of(context).size.width - 64, 820.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Medidas da chapa e espessura do corte (serra), em milímetros.'),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: TextField(controller: widthController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Largura da chapa', suffixText: 'mm'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: heightController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Altura da chapa', suffixText: 'mm'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: kerfController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Serra', suffixText: 'mm'))),
                  ]),
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerRight, child: FilledButton.tonal(
                    onPressed: () {
                      final sw = double.tryParse(widthController.text.replaceAll(',', '.'));
                      final sh = double.tryParse(heightController.text.replaceAll(',', '.'));
                      final k = double.tryParse(kerfController.text.replaceAll(',', '.'));
                      if (sw == null || sh == null || k == null || sw <= 0 || sh <= 0 || k < 0) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe medidas válidas.')));
                        return;
                      }
                      refreshDialog(() {
                        sheetWidth = sw;
                        sheetHeight = sh;
                        plan = calculateCutPlan(sw, sh, k);
                      });
                    },
                    child: const Text('Calcular novamente'),
                  )),
                  const Divider(),
                  Text('Total de chapas: ${plan.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Peças posicionadas: ${plan.fold<int>(0, (total, sheet) => total + sheet.placements.length)} de ${panels.length}'),
                  if (panels.isEmpty) const Text('Adicione peças ao projeto para calcular.'),
                  if (plan.fold<int>(0, (total, sheet) => total + sheet.placements.length) < panels.length)
                    const Text('Atenção: algumas peças não couberam na chapa informada. Confira as medidas.', style: TextStyle(color: Colors.red)),
                  ...List.generate(plan.length, (index) {
                    final sheet = plan[index];
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Chapa ${index + 1} — MDF ${sheet.thickness.toStringAsFixed(0)} mm', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blueGrey.shade50,
                            border: Border.all(color: Colors.blueGrey.shade200),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Visualização da chapa: ${sheetWidth.toStringAsFixed(0)} × ${sheetHeight.toStringAsFixed(0)} mm'),
                              const SizedBox(height: 6),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final ratio = sheetWidth / sheetHeight;
                                  return SizedBox(
                                    width: constraints.maxWidth,
                                    child: AspectRatio(
                                      aspectRatio: ratio,
                                      child: CustomPaint(
                                        painter: CutSheetPainter(
                                          sheet: sheet,
                                          sheetWidth: sheetWidth,
                                          sheetHeight: sheetHeight,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'PEÇAS DESTA CHAPA — MEDIDAS COMPLETAS',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        ...List.generate(sheet.placements.length, (pieceIndex) {
                          final placement = sheet.placements[pieceIndex];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 23,
                                  height: 23,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.blueGrey.shade100,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text('${pieceIndex + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${placement.panel.name} — ${placement.width.toStringAsFixed(0)} × ${placement.height.toStringAsFixed(0)} mm — MDF ${placement.panel.thickness.toStringAsFixed(0)} mm${placement.rotated ? ' — girada' : ''}',
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ]),
                    );
                  }),
                  const SizedBox(height: 8),
                  const Text('Atenção: cálculo preliminar por faixas. Confirme veio, fita de borda, esquadro, refilos e sequência de corte antes de produzir.', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Fechar'))],
        ),
      ),
    ).then((_) { widthController.dispose(); heightController.dispose(); kerfController.dispose(); });
  }

  @override
  Widget build(BuildContext context) {
    final p = current;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planned LS Móveis Sob Medida'),
        backgroundColor: Colors.brown.shade100,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 6,
            child: LayoutBuilder(
              builder: (context, constraints) {
                canvasSize = Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );

                return GestureDetector(
                  onTapDown: (d) => selectAt(d.localPosition),
                  onPanStart: handlePanStart,
                  onPanUpdate: handlePanUpdate,
                  child: Container(
                    color: const Color(0xffeeeeea),
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: ScenePainter(
                        panels: panels,
                        selected: selected,
                        project: project,
                        yaw: yaw,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.brown.shade50,
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('Câmera'),
                      selected: mode == 'camera',
                      onSelected: (_) =>
                          setState(() => mode = 'camera'),
                    ),
                    ChoiceChip(
                      label: const Text('Mover peça'),
                      selected: mode == 'move',
                      onSelected: (_) =>
                          setState(() => mode = 'move'),
                    ),
                    FilledButton.tonal(
                      onPressed: buildCabinet,
                      child: const Text('Construir armário'),
                    ),
                    FilledButton.tonal(
                      onPressed: addDoors,
                      child: const Text('Adicionar portas'),
                    ),
                    FilledButton.tonal(
                      onPressed: addPanel,
                      child: const Text('Adicionar peça'),
                    ),
                    FilledButton.tonal(
                      onPressed: showCutList,
                      child: const Text('Lista de corte'),
                    ),
                    FilledButton.tonal(
                      onPressed: showCutPlan,
                      child: const Text('Plano de corte'),
                    ),
                    FilledButton(
                      onPressed: snapSelected,
                      child: const Text('ENCAIXAR'),
                    ),
                  ],
                ),

                Row(
                  children: [
                    const Text('Zoom'),
                    Expanded(
                      child: Slider(
                        value: zoom,
                        min: 0.4,
                        max: 2.5,
                        onChanged: (v) =>
                            setState(() => zoom = v),
                      ),
                    ),
                    IconButton(
                      onPressed: duplicatePanel,
                      icon: const Icon(Icons.copy),
                      tooltip: 'Duplicar',
                    ),
                    IconButton(
                      onPressed: deletePanel,
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Excluir',
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p == null
                        ? 'Nenhuma peça selecionada'
                        : 'Editando: ${p.name}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  if (p != null) ...[
                    slider('Largura', p.width, 10, 2000,
                      (v) => changePanel((q) => q.width = v)),
                    slider('Altura', p.height, 10, 2500,
                      (v) => changePanel((q) => q.height = v)),
                    slider('Espessura', p.thickness, 3, 1200,
                      (v) => changePanel((q) => q.thickness = v)),

                    if (p.isDoor) ...[
                      const Divider(),
                      const Text(
                        'CONTROLE DA DOBRADIÇA',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      slider(
                        'Abertura da porta',
                        p.rotation,
                        0,
                        110,
                        (v) => changePanel((q) => q.rotation = v),
                      ),
                      Text(
                        p.hingeLeft
                            ? 'Dobradiça esquerda'
                            : 'Dobradiça direita',
                      ),
                      const Divider(),
                      const Text(
                        'REGULAGEM DAS DOBRADIÇAS',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      slider(
                        'Distância das dobradiças das extremidades',
                        p.hingeInset,
                        40,
                        math.max(40.0, p.height / 3).toDouble(),
                        (v) => changePanel((q) => q.hingeInset = v),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'AJUSTE DA FOLGA ENTRE AS PORTAS',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      slider(
                        'Folga entre portas',
                        doorGap,
                        1,
                        15,
                        changeDoorGap,
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: () =>
                                changePanel((q) => q.rotation = 0),
                            child: const Text('Fechar porta'),
                          ),
                          FilledButton.tonal(
                            onPressed: () =>
                                changePanel((q) => q.rotation = 90),
                            child: const Text('Abrir 90°'),
                          ),
                          FilledButton.tonal(
                            onPressed: () =>
                                changePanel((q) => q.rotation = 110),
                            child: const Text('Abrir 110°'),
                          ),
                        ],
                      ),
                    ] else ...[
                      slider('Posição X', p.x, -1500, 1500,
                        (v) => changePanel((q) => q.x = v)),
                      slider('Posição Y', p.y, -100, 2500,
                        (v) => changePanel((q) => q.y = v)),
                      slider('Posição Z', p.z, -1200, 1200,
                        (v) => changePanel((q) => q.z = v)),
                      slider('Rotação', p.rotation, 0, 360,
                        (v) => changePanel((q) => q.rotation = v)),
                    ],
                  ] else ...[
                    const Text('Construa um armário para começar.'),
                    slider('Largura do armário', cabinetWidth, 200, 2000,
                      (v) => setState(() => cabinetWidth = v)),
                    slider('Altura do armário', cabinetHeight, 200, 2500,
                      (v) => setState(() => cabinetHeight = v)),
                    slider('Profundidade', cabinetDepth, 150, 1200,
                      (v) => setState(() => cabinetDepth = v)),
                    slider('Espessura MDF', boardThickness, 6, 30,
                      (v) => setState(() => boardThickness = v)),
                    Row(
                      children: [
                        const Text('Prateleiras:'),
                        IconButton(
                          onPressed: () => setState(() =>
                              shelfCount = (shelfCount - 1).clamp(0, 10).toInt()),
                          icon: const Icon(Icons.remove),
                        ),
                        Text('$shelfCount'),
                        IconButton(
                          onPressed: () => setState(() =>
                              shelfCount = (shelfCount + 1).clamp(0, 10).toInt()),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 8),
                  Text('Peças no projeto: ${panels.length}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class CutSheetPainter extends CustomPainter {
  final CutSheet sheet;
  final double sheetWidth;
  final double sheetHeight;

  CutSheetPainter({
    required this.sheet,
    required this.sheetWidth,
    required this.sheetHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const margin = 12.0;
    final availableWidth = math.max(1.0, size.width - margin * 2);
    final availableHeight = math.max(1.0, size.height - margin * 2);
    final scale = math.min(
      availableWidth / sheetWidth,
      availableHeight / sheetHeight,
    );
    final boardWidth = sheetWidth * scale;
    final boardHeight = sheetHeight * scale;
    final left = (size.width - boardWidth) / 2;
    final top = (size.height - boardHeight) / 2;
    final boardRect = Rect.fromLTWH(left, top, boardWidth, boardHeight);

    canvas.drawRect(
      boardRect,
      Paint()..color = const Color(0xffe6d5b8),
    );
    canvas.drawRect(
      boardRect,
      Paint()
        ..color = Colors.brown.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    for (int i = 0; i < sheet.placements.length; i++) {
      final item = sheet.placements[i];
      final rect = Rect.fromLTWH(
        left + item.x * scale,
        top + item.y * scale,
        item.width * scale,
        item.height * scale,
      );
      final colors = [
        const Color(0xffb9d7ea),
        const Color(0xffc8dfc2),
        const Color(0xfff2d1a8),
        const Color(0xffd7c6e8),
        const Color(0xffe8c4c4),
        const Color(0xffc6d8d3),
      ];
      final fill = colors[i % colors.length];

      canvas.drawRect(rect, Paint()..color = fill);
      canvas.drawRect(
        rect,
        Paint()
          ..color = Colors.blueGrey.shade800
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );

      // O número liga o retângulo à lista completa de medidas abaixo da chapa.
      // Mesmo peças pequenas continuam identificadas na legenda externa.
      if (rect.width >= 13 && rect.height >= 13) {
        final marker = TextPainter(
          text: TextSpan(
            text: '${i + 1}',
            style: TextStyle(
              color: Colors.black87,
              fontSize: math.min(12.0, math.max(7.0, math.min(rect.width, rect.height) * 0.45)),
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
        )..layout(maxWidth: math.max(8.0, rect.width - 2));
        marker.paint(
          canvas,
          Offset(
            rect.left + (rect.width - marker.width) / 2,
            rect.top + (rect.height - marker.height) / 2,
          ),
        );
      }
    }

    final dimensionText = TextPainter(
      text: TextSpan(
        text: '${sheetWidth.toStringAsFixed(0)} × ${sheetHeight.toStringAsFixed(0)} mm',
        style: const TextStyle(
          color: Colors.black54,
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    dimensionText.paint(
      canvas,
      Offset((size.width - dimensionText.width) / 2, size.height - 10),
    );
  }

  @override
  bool shouldRepaint(covariant CutSheetPainter oldDelegate) =>
      oldDelegate.sheet != sheet ||
      oldDelegate.sheetWidth != sheetWidth ||
      oldDelegate.sheetHeight != sheetHeight;
}

class ScenePainter extends CustomPainter {
  final List<Panel> panels;
  final int selected;
  final double yaw;
  final Offset Function(double, double, double, Size) project;

  ScenePainter({
    required this.panels,
    required this.selected,
    required this.project,
    required this.yaw,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Colors.black12
      ..strokeWidth = 1;

    for (int i = -10; i <= 10; i++) {
      canvas.drawLine(
        project(i * 100, 0, -1000, size),
        project(i * 100, 0, 1000, size),
        grid,
      );

      canvas.drawLine(
        project(-1000, 0, i * 100, size),
        project(1000, 0, i * 100, size),
        grid,
      );
    }

    final order = List<int>.generate(panels.length, (i) => i);

    order.sort((a, b) {
      final pa = panels[a];
      final pb = panels[b];

      final da = pa.x * math.sin(yaw) + pa.z * math.cos(yaw);
      final db = pb.x * math.sin(yaw) + pb.z * math.cos(yaw);

      return da.compareTo(db);
    });

    for (final i in order) {
      drawPanel(canvas, size, panels[i], i == selected);
    }

    final hint = TextPainter(
      text: const TextSpan(
        text: 'Selecione uma peça. Arraste para mover ou girar a câmera.',
        style: TextStyle(color: Colors.black54, fontSize: 11),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 20);

    hint.paint(canvas, const Offset(10, 10));
  }

  void drawPanel(Canvas canvas, Size size, Panel p, bool isSelected) {
    final angle = p.rotation * math.pi / 180;
    final c = math.cos(angle);
    final s = math.sin(angle);

    Offset vertex(double x, double y, double z) {
      double rx;
      double rz;

      if (p.isDoor) {
        // A dobradiça fica na lateral da porta.
        final hinge = p.hingeLeft ? -p.width / 2 : p.width / 2;
        final localX = x - hinge;

        // Sentidos opostos para as duas portas.
        // Ambas abrem para fora, em direção a quem olha.
        final direction = p.hingeLeft ? -1.0 : 1.0;
        final doorAngle = p.rotation * math.pi / 180 * direction;

        final cosA = math.cos(doorAngle);
        final sinA = math.sin(doorAngle);

        rx = hinge + localX * cosA + z * sinA;
        rz = -localX * sinA + z * cosA;
      } else {
        rx = x * c + z * s;
        rz = -x * s + z * c;
      }

      return project(
        p.x + rx,
        p.y + y,
        p.z + rz,
        size,
      );
    }

    final x = p.width / 2;
    final y = p.height / 2;
    final z = p.thickness / 2;

    final v = [
      vertex(-x, -y, -z),
      vertex(x, -y, -z),
      vertex(x, y, -z),
      vertex(-x, y, -z),
      vertex(-x, -y, z),
      vertex(x, -y, z),
      vertex(x, y, z),
      vertex(-x, y, z),
    ];

    final faces = [
      [0, 1, 2, 3],
      [4, 5, 6, 7],
      [0, 1, 5, 4],
      [3, 2, 6, 7],
      [0, 3, 7, 4],
      [1, 2, 6, 5],
    ];

    final colors = [
      Colors.brown.shade500,
      Colors.brown.shade300,
      Colors.brown.shade700,
      Colors.brown.shade400,
      Colors.brown.shade600,
      Colors.brown.shade800,
    ];

    for (int i = 0; i < faces.length; i++) {
      final path = Path()
        ..moveTo(v[faces[i][0]].dx, v[faces[i][0]].dy);

      for (int j = 1; j < 4; j++) {
        path.lineTo(v[faces[i][j]].dx, v[faces[i][j]].dy);
      }

      path.close();

      canvas.drawPath(
        path,
        Paint()
          ..color = isSelected
              ? Colors.orange.shade300
              : p.isDoor
                  ? Colors.brown.shade300
                  : colors[i]
          ..style = PaintingStyle.fill,
      );

      canvas.drawPath(
        path,
        Paint()
          ..color = isSelected ? Colors.deepOrange : Colors.black54
          ..strokeWidth = isSelected ? 2.5 : 1
          ..style = PaintingStyle.stroke,
      );
    }

    // DOBRADIÇAS VISÍVEIS: três por porta.
    if (p.isDoor) {
      final hingeX = p.hingeLeft ? -x + 35 : x - 35;
      final edgeX = p.hingeLeft ? -x + 5 : x - 5;

      final safeInset = p.hingeInset.clamp(0.0, y).toDouble();
      final hingePositions = [
        -y + safeInset,
        0.0,
        y - safeInset,
      ];

      final radius = (project(
        p.x + 12,
        p.y,
        p.z,
        size,
      ) - project(
        p.x,
        p.y,
        p.z,
        size,
      )).distance.clamp(2.5, 7.0).toDouble();

      for (final hingeY in hingePositions) {
        final center = vertex(hingeX, hingeY, z + 3);
        final edge = vertex(edgeX, hingeY, z + 3);

        // Braço metálico da dobradiça.
        canvas.drawLine(
          center,
          edge,
          Paint()
            ..color = Colors.blueGrey.shade900
            ..strokeWidth = 2.5,
        );

        // Caneco e acabamento metálico.
        canvas.drawCircle(
          center,
          radius,
          Paint()..color = Colors.blueGrey.shade300,
        );
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..color = Colors.blueGrey.shade900
            ..strokeWidth = 1
            ..style = PaintingStyle.stroke,
        );
        canvas.drawCircle(
          center,
          radius * 0.35,
          Paint()..color = Colors.white70,
        );
      }

      // Maçaneta próxima ao encontro das duas portas.
      final handle = vertex(
        p.hingeLeft ? x - 25 : -x + 25,
        0,
        z + 3,
      );

      canvas.drawCircle(
        handle,
        4,
        Paint()..color = Colors.amber.shade700,
      );
      canvas.drawCircle(
        handle,
        4,
        Paint()
          ..color = Colors.brown.shade900
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke,
      );
    }

    final center = project(p.x, p.y, p.z, size);

    final label = TextPainter(
      text: TextSpan(
        text: p.name,
        style: TextStyle(
          color: Colors.black87,
          fontSize: 10,
          fontWeight:
              isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 120);

    label.paint(canvas, center + const Offset(-30, -8));
  }

  @override
  bool shouldRepaint(covariant ScenePainter oldDelegate) => true;
}
