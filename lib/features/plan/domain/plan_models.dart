class LatestPlanResponse {
  final String sessionId;
  final List<PlanItemView> items;

  LatestPlanResponse({required this.sessionId, required this.items});

  factory LatestPlanResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['itemsList'] as List?) ?? const [];
    return LatestPlanResponse(
      sessionId: (json['sessionId'] ?? '').toString(),
      items: rawItems.map((e) => PlanItemView.fromJson(Map<String, dynamic>.from(e))).toList(),
    );
  }
}

class PlanItemView {
  final String planItemId;
  final int recipeId;
  final String recipeNombre;
  final String? imagenUrl;
  final int dia;
  final String tipoComida; // Desayuno|Almuerzo|Cena|Snack
  final int orden;

  PlanItemView({
    required this.planItemId,
    required this.recipeId,
    required this.recipeNombre,
    required this.imagenUrl,
    required this.dia,
    required this.tipoComida,
    required this.orden,
  });

  factory PlanItemView.fromJson(Map<String, dynamic> json) {
    int i(dynamic v) => (v is num) ? v.toInt() : int.tryParse(v.toString()) ?? 0;
    return PlanItemView(
      planItemId: (json['planItemId'] ?? '').toString(),
      recipeId: i(json['recipeId']),
      recipeNombre: (json['recipeNombre'] ?? '').toString(),
      imagenUrl: json['imagenUrl']?.toString(),
      dia: i(json['dia']),
      tipoComida: (json['tipoComida'] ?? '').toString(),
      orden: i(json['orden']),
    );
  }
}
