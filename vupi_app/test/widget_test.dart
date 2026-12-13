import 'package:flutter_test/flutter_test.dart';
import 'package:vupi_app/vupi_app.dart';

void main() {
  testWidgets('shows setup guidance when Supabase keys are missing', (tester) async {
    await tester.pumpWidget(const VupiApp(supabaseConfigured: false));
    expect(find.text('VUPI.'), findsOneWidget);
    expect(find.text('Falta configurar a conexão segura.'), findsOneWidget);
  });
}
