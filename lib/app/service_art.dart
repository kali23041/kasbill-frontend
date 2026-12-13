import 'data.dart';

String serviceArtwork(AppService service) {
  // Older shop settings can contain plain service names without icon codes.
  final name = service.name.toLowerCase();
  if (name.contains('shoe') || name.contains('sneaker')) return 'shoes';
  if (name.contains('curtain') || name.contains('linen')) return 'home';
  if (name.contains('dry clean')) return 'dry';
  if (name.contains('iron')) {
    return name.contains('wash') ? 'wash-iron' : 'iron';
  }
  return switch (service.icon) {
    'wash' => name.contains('wash') || name.contains('fold') ? 'fold' : 'other',
    'iron' || 'dry' || 'shoes' || 'home' => service.icon,
    _ => 'other',
  };
}
