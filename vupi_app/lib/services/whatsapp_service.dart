import 'package:url_launcher/url_launcher.dart';

class WhatsappService {
  static const phone = '5583988345510';

  static Future<bool> contactDevelopment({
    required String developmentName,
    required String developmentId,
    String? pageUrl,
  }) async {
    final lines = <String>[
      'Olá! Vim pela VUPI e gostaria de informações sobre $developmentName.',
      'Código do empreendimento: $developmentId.',
      if (pageUrl != null && pageUrl.isNotEmpty) 'Link: $pageUrl',
      'Pode me passar valores, plantas e disponibilidade atualizada?',
    ];
    final uri = Uri.https('wa.me', '/$phone', {'text': lines.join('\n')});
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
