class ProfileResult {
  final double caloriasDiarias;
  final double proteinasG;
  final double carbohidratosG;
  final double grasasG;

  final double caloriasPorComida;
  final double proteinasPorComidaG;
  final double carbohidratosPorComidaG;
  final double grasasPorComidaG;

  ProfileResult({
    required this.caloriasDiarias,
    required this.proteinasG,
    required this.carbohidratosG,
    required this.grasasG,
    required this.caloriasPorComida,
    required this.proteinasPorComidaG,
    required this.carbohidratosPorComidaG,
    required this.grasasPorComidaG,
  });

  factory ProfileResult.fromJson(Map<String, dynamic> json) {
    double d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse(v.toString()) ?? 0.0;

    return ProfileResult(
      caloriasDiarias: d(json['caloriasDiarias']),
      proteinasG: d(json['proteinasG']),
      carbohidratosG: d(json['carbohidratosG']),
      grasasG: d(json['grasasG']),
      caloriasPorComida: d(json['caloriasPorComida']),
      proteinasPorComidaG: d(json['proteinasPorComidaG']),
      carbohidratosPorComidaG: d(json['carbohidratosPorComidaG']),
      grasasPorComidaG: d(json['grasasPorComidaG']),
    );
  }
}
