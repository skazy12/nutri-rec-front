import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../../home/home_page.dart';
import 'profile_wizard_provider.dart';

class ProfileWizardPage extends StatefulWidget {
  static const route = '/profile-wizard';
  const ProfileWizardPage({super.key});

  @override
  State<ProfileWizardPage> createState() => _ProfileWizardPageState();
}

class _ProfileWizardPageState extends State<ProfileWizardPage> {
  final _page = PageController();
  int _step = 0;

  final _pesoCtrl = TextEditingController();
  final _tallaCtrl = TextEditingController();
  final _excluirCtrl = TextEditingController();

  @override
  void dispose() {
    _page.dispose();
    _pesoCtrl.dispose();
    _tallaCtrl.dispose();
    _excluirCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(ProfileWizardProvider p) async {
    final now = DateTime.now();
    final initial = p.fechaNacimiento ?? DateTime(now.year - 20, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (picked != null) {
      p.fechaNacimiento = picked;
      p.notifyListeners();
    }
  }

  void _next() {
    if (_step < 2) {
      setState(() => _step++);
      _page.animateToPage(_step, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
      _page.animateToPage(_step, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiClient>();
    final storage = context.read<TokenStorage>();

    return ChangeNotifierProvider(
      create: (_) => ProfileWizardProvider(api: api, storage: storage),
      child: Consumer<ProfileWizardProvider>(
        builder: (context, p, _) {
          // Sync text controllers
          _excluirCtrl.value = _excluirCtrl.value.copyWith(text: p.excluirIdsText);

          return Scaffold(
            appBar: AppBar(
              title: const Text('Completar perfil'),
              leading: _step == 0 ? null : IconButton(onPressed: _back, icon: const Icon(Icons.arrow_back)),
            ),
            body: Column(
              children: [
                if (p.error != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(p.error!, style: const TextStyle(color: Colors.red)),
                  ),

                Expanded(
                  child: PageView(
                    controller: _page,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _Step1Personales(p, _pesoCtrl, _tallaCtrl, _pickDate),
                      _Step2Preferencias(p, _excluirCtrl),
                      _Step3Objetivo(p),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: p.loading
                          ? null
                          : () async {
                              // guardar inputs numéricos del step 1
                              p.pesoKg = double.tryParse(_pesoCtrl.text.trim());
                              p.tallaCm = double.tryParse(_tallaCtrl.text.trim());
                              p.excluirIdsText = _excluirCtrl.text.trim();

                              if (_step < 2) {
                                _next();
                                return;
                              }

                              final ok = await p.submitAll();
                              if (!context.mounted) return;

                              if (ok) {
                                // Si quieres, aquí podrías mostrar un snackbar “Perfil actualizado”
                                Navigator.pushReplacementNamed(context, HomePage.route);
                              }
                            },
                      child: p.loading
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(_step < 2 ? 'Siguiente' : 'Continuar'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------- UI Steps ----------------------------

class _Step1Personales extends StatelessWidget {
  final ProfileWizardProvider p;
  final TextEditingController pesoCtrl;
  final TextEditingController tallaCtrl;
  final Future<void> Function(ProfileWizardProvider) pickDate;

  const _Step1Personales(this.p, this.pesoCtrl, this.tallaCtrl, this.pickDate);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Registros personales', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),

        TextField(
          decoration: const InputDecoration(labelText: 'Nombre'),
          onChanged: (v) => p.nombre = v,
        ),
        const SizedBox(height: 12),

        InkWell(
          onTap: () => pickDate(p),
          child: InputDecorator(
            decoration: const InputDecoration(labelText: 'Fecha de nacimiento'),
            child: Text(
              p.fechaNacimiento == null
                  ? 'dd/mm/aaaa'
                  : '${p.fechaNacimiento!.day.toString().padLeft(2, '0')}/${p.fechaNacimiento!.month.toString().padLeft(2, '0')}/${p.fechaNacimiento!.year}',
            ),
          ),
        ),
        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          value: p.sexoUi,
          decoration: const InputDecoration(labelText: 'Sexo'),
          items: const [
            DropdownMenuItem(value: 'Masculino', child: Text('Masculino')),
            DropdownMenuItem(value: 'Femenino', child: Text('Femenino')),
          ],
          onChanged: (v) => p.sexoUi = v ?? 'Masculino',
        ),
        const SizedBox(height: 12),

        TextField(
          controller: pesoCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Peso actual (kg)'),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: tallaCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Estatura (cm)'),
        ),
        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          value: p.nivelActividad,
          decoration: const InputDecoration(labelText: 'Nivel de actividad física'),
          items: const [
            DropdownMenuItem(value: 'Bajo', child: Text('Bajo')),
            DropdownMenuItem(value: 'Moderado', child: Text('Moderado')),
            DropdownMenuItem(value: 'Alto', child: Text('Alto')),
          ],
          onChanged: (v) => p.nivelActividad = v ?? 'Moderado',
        ),
      ],
    );
  }
}

class _Step2Preferencias extends StatelessWidget {
  final ProfileWizardProvider p;
  final TextEditingController excluirCtrl;
  const _Step2Preferencias(this.p, this.excluirCtrl);

  static const dietas = [
    'Vegana',
    'Vegetariana',
    'Equilibrada',
    'Baja en carbohidratos',
    'Alta en proteínas',
    'Sin gluten',
  ];

  static const restricciones = [
    'Ninguna',
    'Sin lactosa',
    'Hipertenso',
    'Sin gluten',
    'Diabético',
    'Alergia a frutos secos',
  ];

  @override
  Widget build(BuildContext context) {
    final noneSelected = p.restricciones.contains('Ninguna');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Preferencias alimentarias', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          value: p.tipoDieta,
          decoration: const InputDecoration(labelText: 'Tipo de dieta seguida'),
          items: dietas.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
          onChanged: (v) => p.tipoDieta = v ?? 'Equilibrada',
        ),

        const SizedBox(height: 12),
        TextField(
          controller: excluirCtrl,
          keyboardType: TextInputType.text,
          decoration: const InputDecoration(
            labelText: 'Excluir IDs de recetas (por ahora manual)',
            hintText: 'Ej: 1, 2, 10',
          ),
          onChanged: (v) => p.excluirIdsText = v,
        ),

        const SizedBox(height: 18),
        const Text('Restricciones (puedes elegir más de 1; excepto "Ninguna")',
            style: TextStyle(fontWeight: FontWeight.w600)),

        const SizedBox(height: 8),
        ...restricciones.map((r) {
          final checked = p.restricciones.contains(r);
          final disabled = noneSelected && r != 'Ninguna';

          return CheckboxListTile(
            value: checked,
            onChanged: disabled ? null : (_) => p.toggleRestriccion(r),
            title: Text(r),
          );
        }),
      ],
    );
  }
}

class _Step3Objetivo extends StatelessWidget {
  final ProfileWizardProvider p;
  const _Step3Objetivo(this.p);

  static const objetivos = ['Ganar_Músculo', 'Mantener', 'Disminuir_Peso'];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Objetivo nutricional', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          value: p.objetivoNutricional,
          decoration: const InputDecoration(labelText: 'Selecciona tu objetivo'),
          items: objetivos.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
          onChanged: (v) => p.objetivoNutricional = v ?? 'Ganar_Músculo',
        ),

        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          value: p.comidasDiarias,
          decoration: const InputDecoration(labelText: 'Comidas diarias'),
          items: [1, 2, 3, 4, 5].map((n) => DropdownMenuItem(value: n, child: Text('$n'))).toList(),
          onChanged: (v) => p.comidasDiarias = v ?? 4,
        ),

        const SizedBox(height: 18),
        const Text('Tus requerimientos diarios (aproximado)',
            style: TextStyle(fontWeight: FontWeight.w700)),

        const SizedBox(height: 8),
        if (p.result == null)
          const Text('Se calcularán al presionar "Continuar".')
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Calorías: ${p.result!.caloriasDiarias.toStringAsFixed(0)} kcal'),
                  Text('Proteínas: ${p.result!.proteinasG.toStringAsFixed(0)} g'),
                  Text('Carbohidratos: ${p.result!.carbohidratosG.toStringAsFixed(0)} g'),
                  Text('Grasas: ${p.result!.grasasG.toStringAsFixed(0)} g'),
                  const Divider(),
                  Text('Por comida (aprox): ${p.result!.caloriasPorComida.toStringAsFixed(0)} kcal'),
                  Text('Proteínas/Comida: ${p.result!.proteinasPorComidaG.toStringAsFixed(0)} g'),
                  Text('Carbohidratos/Comida: ${p.result!.carbohidratosPorComidaG.toStringAsFixed(0)} g'),
                  Text('Grasas/Comida: ${p.result!.grasasPorComidaG.toStringAsFixed(0)} g'),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
