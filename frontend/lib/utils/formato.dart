String formatarFrequencia(double hz) {
  if (hz == hz.roundToDouble()) return '${hz.round()} Hz';
  return '${hz.toStringAsFixed(1).replaceAll('.', ',')} Hz';
}

String formatarTempo(int segundos) {
  final s = segundos < 0 ? 0 : segundos;
  final m = s ~/ 60;
  final r = s % 60;
  return '${m.toString().padLeft(2, '0')}:${r.toString().padLeft(2, '0')}';
}

String formatarDataHora(DateTime? data) {
  if (data == null) return 'Data não informada';
  final local = data.toLocal();
  final dd = local.day.toString().padLeft(2, '0');
  final mm = local.month.toString().padLeft(2, '0');
  final hh = local.hour.toString().padLeft(2, '0');
  final mi = local.minute.toString().padLeft(2, '0');
  return '$dd/$mm/${local.year} às $hh:$mi';
}
