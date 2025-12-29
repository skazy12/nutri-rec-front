class RecipeDetailView {
  final int id;
  final String nombre;
  final String tipoComida;
  final String? categoriaPlato;

  final String? ingredientes;   // viene como string (según backend)
  final String? preparacion;

  final int? calorias;
  final double? proteinas;
  final double? grasas;
  final double? carbohidratos;
  final double? fibra;
  final double? azucares;
  final double? sodio;

  final String? regionPlato;

  // Flags (en tu backend son strings tipo "Si/No")
  final String? compatibleVegana;
  final String? compatibleVegetariana;
  final String? compatibleBajaCarbo;
  final String? contieneLactosa;
  final String? compatibleSinGluten;
  final String? sinFrutosSecos;
  final String? bajoEnSodio;
  final String? altoProteico;
  final String? bajoEnGrasa;
  final String? altoEnFibra;
  final String? aptoDiabetico;

  final String? fuenteUrl;
  final String? imagenUrl;

  RecipeDetailView({
    required this.id,
    required this.nombre,
    required this.tipoComida,
    required this.categoriaPlato,
    required this.ingredientes,
    required this.preparacion,
    required this.calorias,
    required this.proteinas,
    required this.grasas,
    required this.carbohidratos,
    required this.fibra,
    required this.azucares,
    required this.sodio,
    required this.regionPlato,
    required this.compatibleVegana,
    required this.compatibleVegetariana,
    required this.compatibleBajaCarbo,
    required this.contieneLactosa,
    required this.compatibleSinGluten,
    required this.sinFrutosSecos,
    required this.bajoEnSodio,
    required this.altoProteico,
    required this.bajoEnGrasa,
    required this.altoEnFibra,
    required this.aptoDiabetico,
    required this.fuenteUrl,
    required this.imagenUrl,
  });

  static double? _d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse(v?.toString() ?? '');
  static int? _i(dynamic v) => (v is num) ? v.toInt() : int.tryParse(v?.toString() ?? '');

  factory RecipeDetailView.fromJson(Map<String, dynamic> json) {
    return RecipeDetailView(
      id: _i(json['id']) ?? 0,
      nombre: (json['nombre'] ?? '').toString(),
      tipoComida: (json['tipoComida'] ?? '').toString(),
      categoriaPlato: json['categoriaPlato']?.toString(),
      ingredientes: json['ingredientes']?.toString(),
      preparacion: json['preparacion']?.toString(),
      calorias: _i(json['calorias']),
      proteinas: _d(json['proteinas']),
      grasas: _d(json['grasas']),
      carbohidratos: _d(json['carbohidratos']),
      fibra: _d(json['fibra']),
      azucares: _d(json['azucares']),
      sodio: _d(json['sodio']),
      regionPlato: json['regionPlato']?.toString(),
      compatibleVegana: json['compatibleVegana']?.toString(),
      compatibleVegetariana: json['compatibleVegetariana']?.toString(),
      compatibleBajaCarbo: json['compatibleBajaCarbo']?.toString(),
      contieneLactosa: json['contieneLactosa']?.toString(),
      compatibleSinGluten: json['compatibleSinGluten']?.toString(),
      sinFrutosSecos: json['sinFrutosSecos']?.toString(),
      bajoEnSodio: json['bajoEnSodio']?.toString(),
      altoProteico: json['altoProteico']?.toString(),
      bajoEnGrasa: json['bajoEnGrasa']?.toString(),
      altoEnFibra: json['altoEnFibra']?.toString(),
      aptoDiabetico: json['aptoDiabetico']?.toString(),
      fuenteUrl: json['fuenteUrl']?.toString(),
      imagenUrl: json['imagenUrl']?.toString(),
    );
  }

  bool _isYes(String? v) {
    final x = (v ?? '').trim().toLowerCase();
    return x == 'si' || x == 'sí' || x == 'true' || x == '1';
  }

  /// Chips como la imagen: solo los positivos (Si)
  List<String> buildChips() {
    final chips = <String>[];
    if (_isYes(compatibleVegana)) chips.add('Vegana');
    if (_isYes(compatibleVegetariana)) chips.add('Vegetariana');
    if (_isYes(compatibleSinGluten)) chips.add('Sin Gluten');
    if (_isYes(bajoEnGrasa)) chips.add('Bajo en Grasa');
    if (_isYes(altoEnFibra)) chips.add('Alto en Fibra');
    if (_isYes(aptoDiabetico)) chips.add('Apto Diabético');
    return chips;
  }

  /// Ingredientes: backend lo manda como string; intentamos separarlo en líneas.
  List<String> parseIngredientes() {
    final s = (ingredientes ?? '').trim();
    if (s.isEmpty) return const [];
    // Soporta "1. ...\n2. ..." o "- ..." o "item, item"
    final byLines = s.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (byLines.length >= 2) return byLines;
    return s.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }
}

class AlternativeRecipeView {
  final int id;
  final String nombre;
  final String tipoComida;
  final int? calorias;
  final String? imagenUrl; // si backend no lo manda, queda null

  AlternativeRecipeView({
    required this.id,
    required this.nombre,
    required this.tipoComida,
    required this.calorias,
    required this.imagenUrl,
  });

  static int? _i(dynamic v) => (v is num) ? v.toInt() : int.tryParse(v?.toString() ?? '');

  factory AlternativeRecipeView.fromJson(Map<String, dynamic> json) {
    return AlternativeRecipeView(
      id: _i(json['id']) ?? 0,
      nombre: (json['nombre'] ?? '').toString(),
      tipoComida: (json['tipoComida'] ?? '').toString(),
      calorias: _i(json['calorias']),
      imagenUrl: json['imagenUrl']?.toString(),
    );
  }
}
