import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core.dart';

/// Crea el pago en Mercado Pago (modo prueba) a través de una Edge Function
/// y registra el pago en la tabla payments de Supabase.
Future<void> pagar(Artwork a, String tipo, int monto) async {
  final sb = Supabase.instance.client;
  final r = await sb.functions.invoke('crear-pago', body: {
    'titulo': tipo == 'donacion' ? 'Donación: ${a.title}' : a.title,
    'monto': monto,
  });
  final url = (r.data as Map)['url'] as String;

  await sb.from('payments').insert({
    'artwork_id': a.id,
    'tipo': tipo,
    'monto': monto,
  });
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}