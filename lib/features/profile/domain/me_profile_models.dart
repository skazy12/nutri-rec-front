class RecipeMiniView {
  final int id;
  final String nombre;
  final String tipoComida;
  final String categoriaPlato;
  final String? imagenUrl;

  RecipeMiniView({
    required this.id,
    required this.nombre,
    required this.tipoComida,
    required this.categoriaPlato,
    required this.imagenUrl,
  });

  factory RecipeMiniView.fromJson(Map<String, dynamic> json) {
    int i(dynamic v) => (v is num) ? v.toInt() : int.tryParse(v.toString()) ?? 0;

    return RecipeMiniView(
      id: i(json['id']),
      nombre: (json['nombre'] ?? '').toString(),
      tipoComida: (json['tipoComida'] ?? '').toString(),
      categoriaPlato: (json['categoriaPlato'] ?? '').toString(),
      imagenUrl: json['imagenUrl']?.toString(),
    );
  }
}

class MeProfileView {
  // base
  final String nombre;
  final String sexo;
  final int edad;
  final double peso;
  final double talla;
  final String nivelActividad;
  final int comidasDiarias;
  final String tipoDieta;
  final String objetivoNutricional;

  final List<String> restricciones;

  // ✅ ids (si vienen como números)
  final List<int> excluirIds;

  // ✅ recetas ya resueltas (si vienen como objetos o luego del lookup)
  final List<RecipeMiniView> excluirRecetas;

  // macros
  final double caloriasDiarias;
  final double proteinasG;
  final double carbohidratosG;
  final double grasasG;

  final double caloriasPorComida;
  final double proteinasPorComidaG;
  final double carbohidratosPorComidaG;
  final double grasasPorComidaG;

  // sesión
  final int diasPlan;
  final int topNRecetas;
  final bool almuerzoCenaMisma;


  MeProfileView({
    required this.nombre,
    required this.sexo,
    required this.edad,
    required this.peso,
    required this.talla,
    required this.nivelActividad,
    required this.comidasDiarias,
    required this.tipoDieta,
    required this.objetivoNutricional,
    required this.restricciones,
    required this.excluirIds,
    required this.excluirRecetas,
    required this.caloriasDiarias,
    required this.proteinasG,
    required this.carbohidratosG,
    required this.grasasG,
    required this.caloriasPorComida,
    required this.proteinasPorComidaG,
    required this.carbohidratosPorComidaG,
    required this.grasasPorComidaG,
    required this.diasPlan,
    required this.topNRecetas,
    required this.almuerzoCenaMisma

  });
    // 🔹 Helper para reemplazar recetas excluidas luego del lookup
  MeProfileView copyWithExclusions(List<RecipeMiniView> newExclusions) {
    return MeProfileView(
      nombre: nombre,
      sexo: sexo,
      edad: edad,
      peso: peso,
      talla: talla,
      nivelActividad: nivelActividad,
      comidasDiarias: comidasDiarias,
      tipoDieta: tipoDieta,
      objetivoNutricional: objetivoNutricional,
      restricciones: restricciones,
      excluirIds: excluirIds,
      excluirRecetas: newExclusions,
      caloriasDiarias: caloriasDiarias,
      proteinasG: proteinasG,
      carbohidratosG: carbohidratosG,
      grasasG: grasasG,
      caloriasPorComida: caloriasPorComida,
      proteinasPorComidaG: proteinasPorComidaG,
      carbohidratosPorComidaG: carbohidratosPorComidaG,
      grasasPorComidaG: grasasPorComidaG,
      diasPlan: diasPlan,
      topNRecetas: topNRecetas,
      almuerzoCenaMisma: almuerzoCenaMisma
    );
  }
  // 🔹 Indica si necesitamos resolver excluirIds vía lookup
  bool get needsLookup => excluirRecetas.isEmpty && excluirIds.isNotEmpty;


  factory MeProfileView.fromJson(Map<String, dynamic> json) {
    double d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse(v.toString()) ?? 0.0;
    int i(dynamic v) => (v is num) ? v.toInt() : int.tryParse(v.toString()) ?? 0;

    final rawRestr = (json['restricciones'] as List?) ?? const [];
    final rawExcl = (json['excluirIds'] as List?) ?? const [];

    // ✅ soporta ambos:
    // A) [1,2,3]
    // B) [{id:.., nombre:..}, ...]
    final ids = <int>[];
    final recetas = <RecipeMiniView>[];

    for (final e in rawExcl) {
      if (e is num) {
        ids.add(e.toInt());
      } else if (e is int) {
        ids.add(e);
      } else if (e is Map) {
        recetas.add(RecipeMiniView.fromJson(Map<String, dynamic>.from(e)));
      }
    }

    return MeProfileView(
      nombre: (json['nombre'] ?? '').toString(),
      sexo: (json['sexo'] ?? '').toString(),
      edad: i(json['edad']),
      peso: d(json['peso']),
      talla: d(json['talla']),
      nivelActividad: (json['nivelActividad'] ?? '').toString(),
      comidasDiarias: i(json['comidasDiarias']),
      tipoDieta: (json['tipoDieta'] ?? '').toString(),
      objetivoNutricional: (json['objetivoNutricional'] ?? '').toString(),
      restricciones: rawRestr.map((e) => e.toString()).toList(),
      excluirIds: ids,
      excluirRecetas: recetas,

      caloriasDiarias: d(json['calorias_diarias']),
      proteinasG: d(json['proteinas_g']),
      carbohidratosG: d(json['carbohidratos_g']),
      grasasG: d(json['grasas_g']),

      caloriasPorComida: d(json['calorias_por_comida']),
      proteinasPorComidaG: d(json['proteinas_por_comida_g']),
      carbohidratosPorComidaG: d(json['carbohidratos_por_comida_g']),
      grasasPorComidaG: d(json['grasas_por_comida_g']),

      diasPlan: i(json['dias_plan']),
      topNRecetas: i(json['top_n_recetas']),
      almuerzoCenaMisma: json['almuerzoCenaMisma'] == true,

    );
  }

  
}
