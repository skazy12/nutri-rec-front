import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';


import '../../../../core/network/api_client.dart';

class ExcludedRecipe {
  final int id;
  final String nombre;
  final String? tipoComida;
  final String? categoriaPlato;
  final String? imagenUrl;

  ExcludedRecipe({
    required this.id,
    required this.nombre,
    this.tipoComida,
    this.categoriaPlato,
    this.imagenUrl,
  });

  factory ExcludedRecipe.fromJson(Map<String, dynamic> json) {
    return ExcludedRecipe(
      id: (json['id'] as num).toInt(),
      nombre: (json['nombre'] ?? '').toString(),
      tipoComida: json['tipoComida']?.toString(),
      categoriaPlato: json['categoriaPlato']?.toString(),
      imagenUrl: json['imagenUrl']?.toString(),
    );
  }

  String get subtitle {
    final parts = <String>[];
    if ((tipoComida ?? '').trim().isNotEmpty) parts.add(tipoComida!.trim());
    if ((categoriaPlato ?? '').trim().isNotEmpty) parts.add(categoriaPlato!.trim());
    return parts.join(' · ');
  }
}

class ExcludedRecipesPicker extends StatefulWidget {
  final List<ExcludedRecipe> selected;
  final ValueChanged<List<ExcludedRecipe>> onChanged;

  const ExcludedRecipesPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  State<ExcludedRecipesPicker> createState() => _ExcludedRecipesPickerState();
}

class _ExcludedRecipesPickerState extends State<ExcludedRecipesPicker> {
  final _ctrl = TextEditingController();
  Timer? _debounce;

  bool _loading = false;
  String? _error;
  List<ExcludedRecipe> _results = [];

  @override
  void dispose() {
    _ctrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }
  String _defaultImageByTipo(String? tipoComida) {
    final t = (tipoComida ?? '').toLowerCase();

    if (t.contains('desay')) return 'assets/images/default_breakfast.png';
    if (t.contains('almuerzo') || t.contains('lunch'))
      return 'assets/images/default_lunch.png';
    if (t.contains('cena') || t.contains('dinner'))
      return 'assets/images/default_dinner.png';

    // snack / merienda / fallback
    return 'assets/images/default_snack.png';
  }


  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _search(value.trim());
    });
  }

  Future<void> _search(String q) async {
    if (q.isEmpty) {
      setState(() {
        _results = [];
        _error = null;
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = context.read<ApiClient>();

      final res = await api.recipeSearchApi.search(q: q, limit: 10);

      final list = (res)
          .map((e) => ExcludedRecipe.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      final selectedIds = widget.selected.map((x) => x.id).toSet();
      final filtered = list.where((x) => !selectedIds.contains(x.id)).toList();

      if (!mounted) return;
      setState(() {
        _results = filtered;
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;

      final status = e.response?.statusCode;
      final data = e.response?.data;

      setState(() {
        _results = [];
        _loading = false;

        // ✅ mensaje real para depurar
        _error = 'Error $status: ${data ?? e.message}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _results = [];
        _loading = false;
        _error = 'Error inesperado: $e';
      });
    }
  }

  void _add(ExcludedRecipe r) {
    if (widget.selected.any((x) => x.id == r.id)) return;

    widget.onChanged([...widget.selected, r]);

    _ctrl.clear();
    setState(() {
      _results = [];
      _error = null;
    });

    FocusScope.of(context).unfocus();
  }

  void _remove(int id) {
    widget.onChanged(widget.selected.where((e) => e.id != id).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Excluir recetas de las recomendaciones',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),

        TextField(
          controller: _ctrl,
          onChanged: _onSearch,
          decoration: InputDecoration(
            hintText: 'Buscar por nombre (ej: Huevos Rellenos)',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _loading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : (_ctrl.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _ctrl.clear();
                            setState(() {
                              _results = [];
                              _error = null;
                            });
                          },
                        )),
            border: const OutlineInputBorder(),
          ),
        ),

        if (_error != null) ...[
          const SizedBox(height: 6),
          Text(_error!, style: const TextStyle(color: Colors.red)),
        ],

        if (widget.selected.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.selected
                .map(
                  (e) => Chip(
                    label: Text(e.nombre), // ✅ siempre nombre visible
                    deleteIcon: const Icon(Icons.close),
                    onDeleted: () => _remove(e.id), // ✅ borrar fácil
                  ),
                )
                .toList(),
          ),
        ],

        if (_results.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black12),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _results.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final r = _results[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.grey.shade200,
                    child: ClipOval(
                      child:
                          (r.imagenUrl != null &&
                              r.imagenUrl!.trim().isNotEmpty)
                          ? Image.network(
                              r.imagenUrl!,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) {
                                return Image.asset(
                                  _defaultImageByTipo(r.tipoComida),
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.cover,
                                );
                              },
                            )
                          : Image.asset(
                              _defaultImageByTipo(r.tipoComida),
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  title: Text(r.nombre),
                  subtitle: r.subtitle.isEmpty ? null : Text(r.subtitle),
                  trailing: const Icon(Icons.add),
                  onTap: () => _add(r),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
