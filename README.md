# IPTV BATISTA 2.1 — integração Xtream Codes

Esta atualização implementa a conexão com a API Xtream Codes e o carregamento automático de TV ao vivo, filmes e séries.

## Recursos implementados
- Login Xtream Codes com validação da conexão.
- Armazenamento local das credenciais usando `flutter_secure_storage`.
- Carregamento de categorias e catálogos de canais ao vivo, VOD e séries.
- Busca por nome no catálogo.
- Reprodução de canais e filmes com `video_player`.
- Consulta de episódios de séries e abertura do player.
- Atualização manual do catálogo.

## Gerar o projeto Android e APK
Na pasta deste projeto, com Flutter instalado:

```bash
flutter create --platforms=android .
flutter pub get
flutter analyze
flutter build apk --release
```

APK: `build/app/outputs/flutter-apk/app-release.apk`.

## Configurar no celular
1. Abra IPTV BATISTA.
2. Digite o endereço base do servidor (por exemplo `http://servidor:porta`), usuário e senha.
3. Toque em CONECTAR. O app valida a conta e busca os catálogos.

Não inclua credenciais reais em arquivos do projeto ou no GitHub. O app as guarda no armazenamento seguro do dispositivo. Para maior segurança, prefira servidor HTTPS: conexões HTTP não criptografam o tráfego.

## Observações técnicas
- O servidor precisa oferecer a API Xtream Codes compatível e permitir as requisições do aplicativo.
- O formato de vídeo e a extensão variam conforme o provedor; este starter usa `.ts` para TV ao vivo e `.mp4` para VOD como padrão inicial. Alguns servidores exigem ajustes.
- A API de séries pode devolver várias temporadas; os episódios são carregados pela ação `get_series_info`.
- A configuração Android permite tráfego HTTP para compatibilidade com servidores legados. Use apenas serviços e conteúdos aos quais você tem autorização de acesso.
- Roku, Samsung Tizen e LG webOS exigem aplicativos próprios/adaptados; este pacote Flutter é a versão Android/multiplataforma inicial, não gera esses apps de TV automaticamente.
