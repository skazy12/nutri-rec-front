import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../domain/me_profile_models.dart';

class ProfileEditPage extends StatefulWidget {
  final MeProfileView initial;
  const ProfileEditPage({super.key, required this.initial});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombre;

  late String _sexo;
  late int _edad;
  late double _peso;
  late double _talla;
  late String _nivelActividad;
  late int _comidasDiarias;
  late String _tipoDieta;
  late String _objetivo;
  late bool _almuerzoCenaMisma;


  late int _dias;
  late int _topN;

  final Set<String> _restricciones = {};

  // ✅ excluir: guardamos IDs para payload y un mapa para mostrar nombres
  final Set<int> _excluirIds = {};
  final Map<int, RecipeMiniView> _excluirMap = {}; // id -> receta (para chips con nombre)

  // buscador recetas
  final _q = TextEditingController();
  Timer? _debounce;
  bool _searching = false;
  List<RecipeMiniView> _results = [];

  @override
  void initState() {
    super.initState();
    final p = widget.initial;

    _nombre = TextEditingController(text: p.nombre);

    _sexo = p.sexo;
    _edad = p.edad;
    _peso = p.peso;
    _talla = p.talla;
    _nivelActividad = p.nivelActividad;

    // ✅ comidas diarias entre 1..5
    _comidasDiarias = p.comidasDiarias.clamp(1, 5);

    _tipoDieta = p.tipoDieta;
    _objetivo = p.objetivoNutricional;

    _dias = p.diasPlan;
    _topN = p.topNRecetas;

    _restricciones.addAll(p.restricciones);

    // ids iniciales
    _excluirIds.addAll(p.excluirIds);
    _almuerzoCenaMisma = p.almuerzoCenaMisma;


    // si el backend ya devolvió objetos en excluirRecetas, llenamos el map
    for (final r in p.excluirRecetas) {
      _excluirIds.add(r.id);
      _excluirMap[r.id] = r;
    }

    // (opcional, recomendado) resolver nombres para ids que no vinieron con objeto
    _resolveMissingExclusions();
  }

  Future<void> _resolveMissingExclusions() async {
    final missing = _excluirIds.where((id) => !_excluirMap.containsKey(id)).toList();
    if (missing.isEmpty) return;

    try {
      final api = context.read<ApiClient>();

      // ✅ IMPORTANTE:
      // Si NO tienes este endpoint aún, comenta esta función y listo.
      // Ideal: crear endpoint "lookupByIds" en tu backend o en tu recipeLookupApi.
      final raw = await api.recipeLookupApi.lookupByIds(missing);

      final recetas = raw.map((e) => RecipeMiniView.fromJson(e)).toList();
      if (!mounted) return;

      setState(() {
        for (final r in recetas) {
          _excluirMap[r.id] = r;
        }
      });
    } catch (_) {
      // si falla, no rompemos la pantalla; chips mostrarán "Receta {id}"
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _q.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // ---------- comparación “solo si cambió” ----------
  bool _setEquals<T>(Set<T> a, Set<T> b) {
    if (a.length != b.length) return false;
    for (final x in a) {
      if (!b.contains(x)) return false;
    }
    return true;
  }

  bool _importantFieldsChanged(MeProfileView o) {
    // OJO: nombre NO cuenta aquí
    if (_sexo != o.sexo) return true;
    if (_edad != o.edad) return true;
    if (_peso != o.peso) return true;
    if (_talla != o.talla) return true;
    if (_nivelActividad != o.nivelActividad) return true;
    if (_comidasDiarias != o.comidasDiarias) return true;
    if (_tipoDieta != o.tipoDieta) return true;
    if (_objetivo != o.objetivoNutricional) return true;

    if (!_setEquals(_restricciones, o.restricciones.toSet())) return true;
    if (!_setEquals(_excluirIds, o.excluirIds.toSet())) return true;
    if (_almuerzoCenaMisma != o.almuerzoCenaMisma) return true;


    return false;
  }

  bool _recParamsChanged(MeProfileView o) {
    return _dias != o.diasPlan || _topN != o.topNRecetas;
  }

  // ---------- búsqueda recetas ----------
  void _onQueryChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final term = _q.text.trim();
      await _search(term);
    });
  }

  Future<void> _search(String term) async {
    if (term.length < 2) {
      if (!mounted) return;
      setState(() {
        _results = [];
        _searching = false;
      });
      return;
    }

    setState(() => _searching = true);
    try {
      final api = context.read<ApiClient>();
      final raw = await api.recipeSearchApi.search(q: term, limit: 10);
      final list = raw.map((e) => RecipeMiniView.fromJson(e)).toList();
      if (!mounted) return;
      setState(() => _results = list);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  // ✅ Toggle: selecciona/deselecciona desde resultados y mantiene nombres para chips
  void _toggleExclusion(RecipeMiniView r) {
    setState(() {
      if (_excluirIds.contains(r.id)) {
        _excluirIds.remove(r.id);
        _excluirMap.remove(r.id);
      } else {
        _excluirIds.add(r.id);
        _excluirMap[r.id] = r;

        // UX opcional: limpiar buscador y resultados al seleccionar
        // _q.clear();
        // _results = [];
      }
    });
  }

  Future<void> _save() async {
    final api = context.read<ApiClient>();
    final o = widget.initial;
    final nameChanged = _nombre.text.trim() != o.nombre;
    final importantChanged = _importantFieldsChanged(o);
    final recChanged = _recParamsChanged(o);

    // ✅ Regla: /for-me se ejecuta si cambió cualquier campo clave O días/topN
    final shouldRegenRecommendation = importantChanged || recChanged;

    // si no cambió absolutamente nada, no llamamos endpoints
    if (!nameChanged && !importantChanged && !recChanged) {
      Navigator.pop(context, false);
      return;
    }

    final payloadNombre = _nombre.text.trim().isEmpty ? o.nombre : _nombre.text.trim();

    // Si SOLO cambió nombre, usamos todo lo demás original
    final onlyNameChanged = nameChanged && !importantChanged && !recChanged;

    final sexo = onlyNameChanged ? o.sexo : _sexo;
    final edad = onlyNameChanged ? o.edad : _edad;
    final peso = onlyNameChanged ? o.peso : _peso;
    final talla = onlyNameChanged ? o.talla : _talla;
    final nivelActividad = onlyNameChanged ? o.nivelActividad : _nivelActividad;
    final comidasDiarias = onlyNameChanged ? o.comidasDiarias : _comidasDiarias;
    final tipoDieta = onlyNameChanged ? o.tipoDieta : _tipoDieta;
    final objetivo = onlyNameChanged ? o.objetivoNutricional : _objetivo;

    final restricciones = onlyNameChanged ? o.restricciones : _restricciones.toList();
    final excluirIds = onlyNameChanged ? o.excluirIds : _excluirIds.toList();

    try {
      await api.meProfileApi.updateProfile(
        nombre: payloadNombre,
        sexo: sexo,
        edad: edad,
        peso: peso,
        talla: talla,
        nivelActividad: nivelActividad,
        comidasDiarias: comidasDiarias,
        tipoDieta: tipoDieta,
        objetivoNutricional: objetivo,
        restricciones: restricciones,
        excluirIds: excluirIds,
        almuerzoCenaMisma: onlyNameChanged ? o.almuerzoCenaMisma : _almuerzoCenaMisma,
      );

      if (shouldRegenRecommendation) {
        await api.recommendationApi.generateForMe(dias: _dias, topN: _topN);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('recomendación actualizada')),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('perfil actualizado')),
        );
      }

      if (!mounted) return;
      // ✅ devolvemos true solo si hubo recomendación nueva
      Navigator.pop(context, shouldRegenRecommendation);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sexoItems = const [
      DropdownMenuItem(value: 'M', child: Text('Masculino')),
      DropdownMenuItem(value: 'F', child: Text('Femenino')),
    ];

    final actividadItems = const [
      DropdownMenuItem(value: 'Bajo', child: Text('Bajo')),
      DropdownMenuItem(value: 'Moderado', child: Text('Moderado')),
      DropdownMenuItem(value: 'Alto', child: Text('Alto')),
    ];

    // Ajusta estas listas a tus enums reales
    final dietas = const [
      'Equilibrada',
      'Vegetariana',
      'Vegana',
      'Baja en carbohidratos',
      'Alta en proteínas',
      'Sin gluten',
    ];

    final objetivos = const ['Ganar_Músculo', 'Mantener', 'Disminuir_Peso'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar perfil'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombre,
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: _sexo,
              items: sexoItems,
              onChanged: (v) => setState(() => _sexo = v ?? _sexo),
              decoration: const InputDecoration(labelText: 'Sexo'),
            ),

            const SizedBox(height: 10),
            TextFormField(
              initialValue: _edad.toString(),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Edad'),
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                if (n == null || n <= 0) return 'Edad inválida';
                return null;
              },
              onChanged: (v) => _edad = int.tryParse(v) ?? _edad,
            ),

            const SizedBox(height: 10),
            TextFormField(
              initialValue: _peso.toString(),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Peso (kg)'),
              validator: (v) {
                final n = double.tryParse((v ?? '').trim());
                if (n == null || n <= 0) return 'Peso inválido';
                return null;
              },
              onChanged: (v) => _peso = double.tryParse(v) ?? _peso,
            ),

            const SizedBox(height: 10),
            TextFormField(
              initialValue: _talla.toString(),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Talla (cm)'),
              validator: (v) {
                final n = double.tryParse((v ?? '').trim());
                if (n == null || n <= 0) return 'Talla inválida';
                return null;
              },
              onChanged: (v) => _talla = double.tryParse(v) ?? _talla,
            ),

            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _nivelActividad,
              items: actividadItems,
              onChanged: (v) => setState(() => _nivelActividad = v ?? _nivelActividad),
              decoration: const InputDecoration(labelText: 'Nivel de actividad'),
            ),

            const SizedBox(height: 10),

            // ✅ Comidas diarias 1..5 (lista)
            DropdownButtonFormField<int>(
              value: _comidasDiarias.clamp(1, 5),
              decoration: const InputDecoration(labelText: 'Comidas diarias'),
              items: List.generate(5, (i) => i + 1)
                  .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                  .toList(),
              onChanged: (v) => setState(() => _comidasDiarias = (v ?? _comidasDiarias).clamp(1, 5)),
            ),

            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _tipoDieta,
              items: dietas.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
              onChanged: (v) => setState(() => _tipoDieta = v ?? _tipoDieta),
              decoration: const InputDecoration(labelText: 'Tipo de dieta'),
            ),

            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _objetivo,
              items: objetivos.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
              onChanged: (v) => setState(() => _objetivo = v ?? _objetivo),
              decoration: const InputDecoration(labelText: 'Objetivo nutricional'),
            ),

            const SizedBox(height: 18),
            const Text('Recomendación (for-me)', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: _dias.toString(),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Días'),
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                if (n == null || n <= 0) return 'Inválido';
                return null;
              },
              onChanged: (v) => _dias = int.tryParse(v) ?? _dias,
            ),
            const SizedBox(height: 10),
            TextFormField(
              initialValue: _topN.toString(),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Top N'),
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                if (n == null || n <= 0) return 'Inválido';
                return null;
              },
              onChanged: (v) => _topN = int.tryParse(v) ?? _topN,
            ),

            const SizedBox(height: 18),
            const Text('Restricciones', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _restricciones.isEmpty
                  ? [const Chip(label: Text('Ninguna'))]
                  : _restricciones.map((r) {
                      return InputChip(
                        label: Text(r),
                        onDeleted: () => setState(() => _restricciones.remove(r)),
                      );
                    }).toList(),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () async {
                // Mini selector simple (puedes reemplazar por el tuyo)
                final options = ['Sin lactosa', 'Hipertenso', 'Diabético', 'Sin gluten'];
                final chosen = await showModalBottomSheet<String>(
                  context: context,
                  builder: (_) => ListView(
                    children: options.map((o) {
                      return ListTile(
                        title: Text(o),
                        onTap: () => Navigator.pop(context, o),
                      );
                    }).toList(),
                  ),
                );
                if (chosen != null) setState(() => _restricciones.add(chosen));
              },
              icon: const Icon(Icons.add),
              label: const Text('Agregar restricción'),
            ),

            const SizedBox(height: 18),
            const Text('Recetas excluidas', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),

            TextField(
              controller: _q,
              decoration: InputDecoration(
                labelText: 'Buscar receta (ej: platano)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _q.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _q.clear();
                          setState(() => _results = []);
                        },
                      ),
              ),
              onChanged: _onQueryChanged,
            ),
            const SizedBox(height: 10),

            if (_searching) const Center(child: CircularProgressIndicator()),

            // ✅ resultados con toggle y se puede deseleccionar si ya está marcado
            ..._results.map((r) {
              final selected = _excluirIds.contains(r.id);
              return Card(
                child: InkWell(
                  onTap: () => _toggleExclusion(r), // tocar card también toggle
                  child: CheckboxListTile(
                    value: selected,
                    onChanged: (_) => _toggleExclusion(r),
                    title: Text(r.nombre),
                    subtitle: Text('${r.tipoComida} • ${r.categoriaPlato}'),
                  ),
                ),
              );
            }),

            const SizedBox(height: 10),

            // ✅ chips con NOMBRE + X para quitar
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _excluirIds.isEmpty
                  ? [const Chip(label: Text('Sin exclusiones'))]
                  : _excluirIds.map((id) {
                      final r = _excluirMap[id];
                      final label = r?.nombre ?? 'Receta $id';
                      return InputChip(
                        label: Text(label),
                        onDeleted: () {
                          setState(() {
                            _excluirIds.remove(id);
                            _excluirMap.remove(id);
                          });
                        },
                      );
                    }).toList(),
            ),
            Card(
              child: SwitchListTile(
                title: const Text('Almuerzo y Cena iguales'),
                subtitle: const Text('La cena repetirá la receta de almuerzo.'),
                value: _almuerzoCenaMisma,
                onChanged: (v) => setState(() => _almuerzoCenaMisma = v),
              ),
            ),

            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Guardar cambios'),
            ),
          ],
        ),
      ),
    );
  }
}
