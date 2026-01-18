import 'package:flutter/material.dart';
import 'package:nutri_rec_front/core/network/api_error.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../domain/recipe_detail_models.dart';

class RecipeDetailPageArgs {
  final String planItemId;
  final int recipeId;
  final String recipeNombre;
  final String? imagenUrl;
  final bool consumido;
  final String fechaPlanificada; // "YYYY-MM-DD"

  RecipeDetailPageArgs({
    required this.planItemId,
    required this.recipeId,
    required this.recipeNombre,
    required this.imagenUrl,
    required this.consumido,
    required this.fechaPlanificada,
  });
}

class RecipeDetailPage extends StatefulWidget {
  static const route = '/recipe-detail';
  final RecipeDetailPageArgs args;

  const RecipeDetailPage({super.key, required this.args});

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  bool _loading = true;
  String? _error;

  RecipeDetailView? _recipe;
  List<AlternativeRecipeView> _alts = [];

  int? _selectedAltIndex; // ✅ alternativa seleccionada
  bool _swapping = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = context.read<ApiClient>();

      final r1 = api.recipesApi.getById(widget.args.recipeId);
      final r2 = api.planItemsApi.alternatives(
        widget.args.planItemId,
        limit: 5,
      );

      final results = await Future.wait([r1, r2]);

      final recipeJson = results[0] as Map<String, dynamic>;
      final altsJson = results[1] as List<dynamic>;

      setState(() {
        _recipe = RecipeDetailView.fromJson(recipeJson);
        _alts = altsJson
            .map(
              (e) =>
                  AlternativeRecipeView.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList();
        _selectedAltIndex = _alts.isNotEmpty ? 0 : null;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = ApiError.from(e).message;
        _loading = false;
      });
    }
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      margin: const EdgeInsets.only(right: 8, bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF2E7D32),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  // Fallback simple (por ahora)
  Widget _netImage(
    String? url, {
    double? w,
    double? h,
    BoxFit fit = BoxFit.cover,
  }) {
    final u = (url ?? '').trim();
    if (u.isEmpty) {
      return Image.asset(
        'assets/images/default_lunch.png',
        width: w,
        height: h,
        fit: fit,
      );
    }
    return Image.network(
      u,
      width: w,
      height: h,
      fit: fit,
      errorBuilder: (_, __, ___) => Image.asset(
        'assets/images/default_lunch.png',
        width: w,
        height: h,
        fit: fit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _recipe;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del alimento')),
      body: Stack(
        children: [
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(_error!, textAlign: TextAlign.center),
                  ),
                )
              : r == null
              ? const Center(child: Text('No hay datos'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // ================= HEADER =================
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.nombre,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Tipo: ${r.tipoComida}${(r.categoriaPlato ?? '').trim().isEmpty ? '' : ', ${r.categoriaPlato}'}',
                                style: const TextStyle(color: Colors.black54),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                children: r.buildChips().map(_chip).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _netImage(
                            r.imagenUrl ?? widget.args.imagenUrl,
                            w: 92,
                            h: 92,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // ================= INGREDIENTES =================
                    const Text(
                      'Ingredientes',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...r.parseIngredientes().map(
                      (it) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(it),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ================= PREPARACIÓN =================
                    const Text(
                      'Preparación',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      (r.preparacion ?? '').trim().isEmpty
                          ? '—'
                          : r.preparacion!.trim(),
                    ),

                    const SizedBox(height: 18),

                    // ================= INFO NUTRICIONAL =================
                    const Text(
                      'Información nutricional del alimento',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _NutritionTable(r: r),

                    const SizedBox(height: 18),

                    // ================= SUGERENCIAS =================
                    const Text(
                      'Sugerencias de alimentos similares',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),

                    SizedBox(
                      height: 175,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _alts.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, idx) {
                          final a = _alts[idx];
                          final selected = idx == _selectedAltIndex;

                          return GestureDetector(
                            onTap: _swapping
                                ? null
                                : () => setState(() => _selectedAltIndex = idx),
                            child: _AlternativeCard(
                              alt: a,
                              selected: selected,
                              netImage: _netImage,
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ================= BOTONES ABAJO =================
                    if (_selectedAltIndex != null && _alts.isNotEmpty) ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _swapping
                                  ? null
                                  : () {
                                      final alt = _alts[_selectedAltIndex!];
                                      Navigator.pushNamed(
                                        context,
                                        RecipeDetailPage.route,
                                        arguments: RecipeDetailPageArgs(
                                          planItemId: widget.args.planItemId,
                                          recipeId: alt.id,
                                          recipeNombre: alt.nombre,
                                          imagenUrl: alt.imagenUrl,
                                          consumido: false,
                                          fechaPlanificada:
                                              widget.args.fechaPlanificada,
                                        ),
                                      );
                                    },
                              child: const Text('Ver detalle'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: (widget.args.consumido || _swapping)
                                  ? null
                                  : () async {
                                      final alt = _alts[_selectedAltIndex!];
                                      final api = context.read<ApiClient>();

                                      setState(() => _swapping = true);

                                      try {
                                        await api.planItemsApi.swap(
                                          planItemId: widget.args.planItemId,
                                          newRecipeId: alt.id,
                                          motivo: 'gustos',
                                          fecha: widget.args.fechaPlanificada,
                                        );

                                        if (!mounted) return;
                                        Navigator.pop(context, true);
                                      } catch (e) {
                                        final err = ApiError.from(e);
                                        if (!mounted) return;

                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(err.message)),
                                        );

                                        setState(() => _swapping = false);
                                      }
                                    },
                              child: const Text('Cambiar'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),

          // ================= OVERLAY DE CARGA (bloquea interacción) =================
          if (_swapping) ...[
            const ModalBarrier(dismissible: false, color: Colors.black38),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }
}

// ================= INFO NUTRICIONAL (2 columnas como la foto) =================

class _NutritionTable extends StatelessWidget {
  final RecipeDetailView r;
  const _NutritionTable({required this.r});

  String _fmtNum(num? v, {String suffix = ''}) {
    if (v == null) return '—';
    final s = (v % 1 == 0) ? v.toInt().toString() : v.toString();
    return '$s$suffix';
  }

  @override
  Widget build(BuildContext context) {
    // Izquierda como tu screenshot
    final left = <_NutRow>[
      _NutRow('Calorías', _fmtNum(r.calorias, suffix: ' kcal')),
      _NutRow('Proteínas', _fmtNum(r.proteinas, suffix: 'g')),
      _NutRow('Grasas', _fmtNum(r.grasas, suffix: 'g')),
      _NutRow('Carbohidratos', _fmtNum(r.carbohidratos, suffix: 'g')),
      _NutRow('Sodio', _fmtNum(r.sodio, suffix: 'mg')),
    ];

    // Derecha como tu screenshot
    final right = <_NutRow>[
      _NutRow('Fibra', _fmtNum(r.fibra, suffix: 'g')),
      _NutRow('Azúcares', _fmtNum(r.azucares, suffix: 'g')),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(children: left.map((e) => e.build()).toList())),
        const SizedBox(width: 24),
        Expanded(child: Column(children: right.map((e) => e.build()).toList())),
      ],
    );
  }
}

class _NutRow {
  final String label;
  final String value;
  _NutRow(this.label, this.value);

  Widget build() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text('$label:', style: const TextStyle(color: Colors.black87))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// =================== CARD SIMPLE (SIN BOTONES) ===================

class _AlternativeCard extends StatelessWidget {
  final AlternativeRecipeView alt;
  final bool selected;
  final Widget Function(String? url, {double? w, double? h, BoxFit fit}) netImage;

  const _AlternativeCard({
    required this.alt,
    required this.selected,
    required this.netImage,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 175, // ✅ igual al carrusel
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? Colors.green : Colors.transparent, width: 2),
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: netImage(alt.imagenUrl, w: 160, h: 90, fit: BoxFit.cover),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                alt.nombre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${alt.tipoComida}${alt.calorias == null ? '' : ' • ${alt.calorias} cal'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
