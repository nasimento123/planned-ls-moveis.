# Planned LS Móveis Sob Medida — build online

## Gerar APK sem instalar programas no computador

1. Crie uma conta gratuita em https://github.com/.
2. Crie um repositório novo, por exemplo `planned-ls-moveis`.
3. Envie para o repositório o conteúdo desta pasta (incluindo a pasta oculta `.github`).
4. Abra a aba **Actions** do repositório.
5. Se aparecer um aviso para habilitar Actions, clique em **I understand my workflows, go ahead and enable them**.
6. Abra o workflow **Gerar APK Android** e clique em **Run workflow** (ou aguarde o build automático após enviar os arquivos).
7. Quando terminar com status verde, abra a execução e baixe o artefato **planned-ls-moveis-apk** na seção **Artifacts**.
8. Extraia o ZIP baixado: dentro estará `app-release.apk`. Envie esse APK para seu celular Android e instale.

A compilação ocorre nos servidores do GitHub Actions; não precisa instalar Flutter nem Android Studio no computador.

## Conteúdo
- `lib/main.dart`: aplicativo Flutter fornecido.
- `pubspec.yaml`: configuração do projeto.
- `.github/workflows/android-apk.yml`: automação de compilação na nuvem.

O repositório pode ser privado. A disponibilidade e os limites de minutos do GitHub Actions dependem da conta e das configurações do GitHub.
