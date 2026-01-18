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
  final String tipoComida;
  final int orden;

  final bool consumido;
  final DateTime? fechaPlanificada;

  PlanItemView({
    required this.planItemId,
    required this.recipeId,
    required this.recipeNombre,
    required this.imagenUrl,
    required this.dia,
    required this.tipoComida,
    required this.orden,
    required this.consumido,
    required this.fechaPlanificada,
  });

  factory PlanItemView.fromJson(Map<String, dynamic> json) {
    int i(dynamic v) => (v is num) ? v.toInt() : int.tryParse(v.toString()) ?? 0;

    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      final s = v.toString().trim();
      if (s.isEmpty) return null;
      return DateTime.tryParse(s);
    }

    bool b(dynamic v) {
      if (v is bool) return v;
      final s = (v ?? '').toString().toLowerCase();
      return s == 'true' || s == '1' || s == 'si' || s == 'sí';
    }

    return PlanItemView(
      planItemId: (json['planItemId'] ?? '').toString(),
      recipeId: i(json['recipeId']),
      recipeNombre: (json['recipeNombre'] ?? '').toString(),

      // Soporta ambos nombres por compatibilidad:
      imagenUrl: (json['recipeImagenUrl'] ?? json['imagenUrl'])?.toString(),

      dia: i(json['dia']),
      tipoComida: (json['tipoComida'] ?? '').toString(),
      orden: i(json['orden']),

      consumido: b(json['consumido']),
      fechaPlanificada: parseDate(json['fechaPlanificada']),
    );
  }
}
