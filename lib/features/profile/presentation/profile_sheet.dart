import 'package:flutter/material.dart';
import 'package:nutri_rec_front/features/profile/presentation/profile_edit_page.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../domain/me_profile_models.dart';
import '../../recipe/data/recipe_lookup_api.dart';

class ProfileSheet extends StatefulWidget {
  const ProfileSheet({super.key});

  @override
  State<ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<ProfileSheet> {
  bool _loading = true;
  String? _error;
  MeProfileView? _profile;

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

    // 1) GET perfil
    final json = await api.meProfileApi.getProfile();
    final p = MeProfileView.fromJson(json);

    // 2) Si excluirIds viene como números, hacemos lookup y reemplazamos excluirRecetas
    if (p.needsLookup) {
      final raw = await api.recipeLookupApi.lookupByIds(p.excluirIds);
      final recetas = raw.map((e) => RecipeMiniView.fromJson(e)).toList();

      setState(() {
        _profile = p.copyWithExclusions(recetas); // ✅ (ver punto 4)
        _loading = false;
      });
    } else {
      setState(() {
        _profile = p;
        _loading = false;
      });
    }
  } catch (e) {
    setState(() {
      _error = e.toString();
      _loading = false;
    });
  }
}


  String _sexoUi(String v) => v == 'F' ? 'Femenino' : 'Masculino';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.95,
        builder: (_, controller) {
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? _ErrorBox(message: _error!, onRetry: _load)
                : _profile == null
                ? _ErrorBox(message: 'No se encontró perfil.', onRetry: _load)
                : ListView(
                    controller: controller,
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        children: [
                          // dentro del Row(...) donde está "Mi Perfil"
                          IconButton(
                            icon: const Icon(Icons.edit),
                            tooltip: 'Editar perfil',
                            onPressed: () async {
                              final p = _profile;
                              if (p == null) return;

                              final regen = await Navigator.of(context)
                                  .push<bool>(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ProfileEditPage(initial: p),
                                    ),
                                  );

                              if (!context.mounted) return;

                              // 🔁 Si se regeneró recomendación, avisamos al Home
                              if (regen == true) {
                                Navigator.pop(context, true);
                              } else {
                                // Solo cambios de perfil → recargamos perfil no editable
                                _load();
                              }
                            },
                          ),

                          IconButton(
                            onPressed: _load,
                            icon: const Icon(Icons.refresh),
                            tooltip: 'Actualizar',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                              _InfoCard(
                                title: _profile!.nombre,
                                subtitle:
                                    '${_sexoUi(_profile!.sexo)} • ${_profile!.edad} años • ${_profile!.peso.toStringAsFixed(1)} kg • ${_profile!.talla.toStringAsFixed(0)} cm',
                                chips: [
                                  _profile!.nivelActividad,
                                  '${_profile!.comidasDiarias} comidas/día',
                                  _profile!.tipoDieta,
                                  _profile!.objetivoNutricional,
                                ],
                              ),

                              const SizedBox(height: 12),

                              _SectionTitle('Requerimientos diarios (aproximado)'),
                              const SizedBox(height: 10),

                              _MacroChart(
                                kcal: _profile!.caloriasDiarias,
                                p: _profile!.proteinasG,
                                c: _profile!.carbohidratosG,
                                f: _profile!.grasasG,
                              ),

                              const SizedBox(height: 12),

                              _TwoCols(
                                leftTitle: 'Por comida (aprox.)',
                                leftLines: [
                                  'Cal: ${_profile!.caloriasPorComida.toStringAsFixed(0)} kcal',
                                  'P: ${_profile!.proteinasPorComidaG.toStringAsFixed(0)} g',
                                  'C: ${_profile!.carbohidratosPorComidaG.toStringAsFixed(0)} g',
                                  'G: ${_profile!.grasasPorComidaG.toStringAsFixed(0)} g',
                                ],
                                rightTitle: 'Última sesión',
                                rightLines: [
                                  'Días plan: ${_profile!.diasPlan}',
                                  'Top N recetas: ${_profile!.topNRecetas}',
                                ],
                              ),

                              const SizedBox(height: 12),

                              _SectionTitle('Restricciones'),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _profile!.restricciones.isEmpty
                                    ? [const Chip(label: Text('Ninguna'))]
                                    : _profile!.restricciones.map((r) => Chip(label: Text(r))).toList(),
                              ),

                              const SizedBox(height: 14),

                              _SectionTitle('Recetas excluidas'),
                              const SizedBox(height: 8),

                              if (_profile!.excluirRecetas.isEmpty)
                                const Text('No tienes recetas excluidas.')
                              else
                                ..._profile!.excluirRecetas.map((r) => _RecipeMiniTile(r)),
                            ],
                          ),
          );
        },
      ),
    );
  }
}

// -------------------- Widgets internos --------------------

class _ErrorBox extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorBox({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline, size: 42),
          const SizedBox(height: 10),
          const Text('No se pudo cargar el perfil', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: onRetry, child: const Text('Reintentar')),
        ]),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14));
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<String> chips;

  const _InfoCard({required this.title, required this.subtitle, required this.chips});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(subtitle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: chips.map((c) => Chip(label: Text(c))).toList(),
          ),
        ]),
      ),
    );
  }
}

class _TwoCols extends StatelessWidget {
  final String leftTitle;
  final List<String> leftLines;
  final String rightTitle;
  final List<String> rightLines;

  const _TwoCols({
    required this.leftTitle,
    required this.leftLines,
    required this.rightTitle,
    required this.rightLines,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(leftTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ...leftLines.map((t) => Text(t)),
              ]),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(rightTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ...rightLines.map((t) => Text(t)),
              ]),
            ),
          ),
        ),
      ],
    );
  }
}

class _MacroChart extends StatelessWidget {
  final double kcal;
  final double p;
  final double c;
  final double f;

  const _MacroChart({required this.kcal, required this.p, required this.c, required this.f});

  double _max(double a, double b) => a > b ? a : b;

  @override
  Widget build(BuildContext context) {
    // Escala simple: se basa en el macro mayor
    final maxVal = _max(p, _max(c, f));
    double h(double v) => maxVal <= 0 ? 0 : (v / maxVal);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              const Text('Macros diarios', style: TextStyle(fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('Cal: ${kcal.toStringAsFixed(0)} kcal'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _Bar(label: 'P', value: p, factor: h(p))),
              const SizedBox(width: 10),
              Expanded(child: _Bar(label: 'C', value: c, factor: h(c))),
              const SizedBox(width: 10),
              Expanded(child: _Bar(label: 'G', value: f, factor: h(f))),
            ],
          ),
          const SizedBox(height: 8),
          const Text('P=Proteínas, C=Carbohidratos, G=Grasas (valores aproximados)'),
        ]),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final String label;
  final double value;
  final double factor; // 0..1
  const _Bar({required this.label, required this.value, required this.factor});

  @override
  Widget build(BuildContext context) {
    final h = 110.0 * (factor.clamp(0.0, 1.0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toStringAsFixed(0)} g', style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: Colors.black12,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.85),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RecipeMiniTile extends StatelessWidget {
  final RecipeMiniView r;
  const _RecipeMiniTile(this.r);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 46,
            height: 46,
            child: (r.imagenUrl != null && r.imagenUrl!.trim().isNotEmpty)
                ? Image.network(
                    r.imagenUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: Colors.black12),
                  )
                : Container(color: Colors.black12),
          ),
        ),
        title: Text(r.nombre, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${r.tipoComida} • ${r.categoriaPlato}'),
        trailing: Text('#${r.id}'),
      ),
    );
  }
}
