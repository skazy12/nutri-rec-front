import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/presentation/auth_provider.dart';
import '../../core/network/api_client.dart';
import '../plan/domain/plan_models.dart';
import '../profile/presentation/profile_sheet.dart';
import '../recipe/presentation/recipe_detail_page.dart';
import '../../core/network/api_error.dart';



class HomePage extends StatefulWidget {
  static const route = '/home';
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _loading = true;
  String? _error;
  LatestPlanResponse? _latest;

  @override
  void initState() {
    super.initState();
    _loadLatestPlan();
  }

  Future<void> _loadLatestPlan() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = context.read<ApiClient>();
      final json = await api.plansApi.latest(); // GET /api/plans/latest
      final latest = LatestPlanResponse.fromJson(json);

      // Ordena items por dia, luego por orden
      latest.items.sort((a, b) {
        final c = a.dia.compareTo(b.dia);
        if (c != 0) return c;
        return a.orden.compareTo(b.orden);
      });

      setState(() {
        _latest = latest;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString(); // si quieres, lo hacemos con ApiError.from(e).message
        _loading = false;
      });
    }
  }

  // Imagen default por tipo
  String _defaultImageByTipo(String tipo) {
    switch (tipo) {
      case 'Desayuno':
        return 'assets/images/default_breakfast.png';
      case 'Almuerzo':
        return 'assets/images/default_lunch.png';
      case 'Cena':
        return 'assets/images/default_dinner.png';
      case 'Snack':
      default:
        return 'assets/images/default_snack.png';
    }
  }

  IconData _iconByTipo(String tipo) {
    switch (tipo) {
      case 'Desayuno':
        return Icons.wb_sunny_outlined;
      case 'Almuerzo':
        return Icons.restaurant_outlined;
      case 'Cena':
        return Icons.nightlight_round;
      case 'Snack':
      default:
        return Icons.cookie_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        leading: IconButton(
          icon: const Icon(Icons.person_outline),
          onPressed: () async {
            final regen = await showModalBottomSheet<bool>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const ProfileSheet(),
            );

            if (regen == true) {
              _loadLatestPlan(); // ✅ trae la sesión actual recién creada
            }
          },
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _loadLatestPlan,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _ErrorView(message: _error!, onRetry: _loadLatestPlan)
          : _latest == null || _latest!.items.isEmpty
          ? _EmptyPlanView(onReload: _loadLatestPlan)
          : _PlanListView(
              sessionId: _latest!.sessionId,
              items: _latest!.items,
              defaultImageByTipo: _defaultImageByTipo,
              iconByTipo: _iconByTipo,
              onPlanChanged: _loadLatestPlan,
            ),
    );
  }
}

// ---------------- UI Widgets ----------------

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 42),
            const SizedBox(height: 10),
            const Text('No se pudo cargar tu plan', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}

class _EmptyPlanView extends StatelessWidget {
  final VoidCallback onReload;
  const _EmptyPlanView({required this.onReload});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 42),
            const SizedBox(height: 10),
            const Text('Aún no tienes un plan generado', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Completa tu perfil o genera una recomendación para ver tu plan aquí.'),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onReload, child: const Text('Actualizar')),
          ],
        ),
      ),
    );
  }
}

class _PlanListView extends StatelessWidget {
  final String sessionId;
  final List<PlanItemView> items;
  final String Function(String tipo) defaultImageByTipo;
  final IconData Function(String tipo) iconByTipo;
  final Future<void> Function() onPlanChanged;

  const _PlanListView({
    required this.sessionId,
    required this.items,
    required this.defaultImageByTipo,
    required this.iconByTipo,
    required this.onPlanChanged,
    
  });

  @override
  Widget build(BuildContext context) {
    // Agrupar por día
    final Map<int, List<PlanItemView>> byDay = {};
    for (final it in items) {
      byDay.putIfAbsent(it.dia, () => []).add(it);
    }

    final days = byDay.keys.toList()..sort();

    return RefreshIndicator(
      onRefresh: () async {
        // El refresh real lo hace el botón, pero esto permite pull-to-refresh
        // Puedes conectarlo a provider si quieres.
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: days.length + 1,
        itemBuilder: (context, idx) {
          if (idx == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Plan generado Actual, Se recomienda seguirlo para mejores resultados.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            );
          }

          final day = days[idx - 1];
          final dayItems = byDay[day]!..sort((a, b) => a.orden.compareTo(b.orden));

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Día $day',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...dayItems.map(
                    (it) => _MealTile(
                      key: ValueKey(it.planItemId),
                      item: it,
                      onPlanChanged: onPlanChanged,
                    ),

                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


class _MealTile extends StatefulWidget {
  final PlanItemView item;
  final Future<void> Function() onPlanChanged;

  const _MealTile({
    super.key,
    required this.item,
    required this.onPlanChanged,
  });

  @override
  State<_MealTile> createState() => _MealTileState();
}

class _MealTileState extends State<_MealTile> {
  bool _busy = false;
  late bool _checked;

  @override
  void initState() {
    super.initState();
    _checked = widget.item.consumido;
  }

  @override
  void didUpdateWidget(covariant _MealTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sincroniza el estado local si el backend devolvió un valor distinto al recargar.
    if (oldWidget.item.consumido != widget.item.consumido) {
      _checked = widget.item.consumido;
    }
  }

  Future<bool> _confirmUndo() async {
    // Dialogo de confirmación al desmarcar consumo.
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Desmarcar consumo'),
        content: const Text('¿Seguro que quieres desmarcar este alimento como consumido?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sí, desmarcar')),
        ],
      ),
    );
    return res == true;
  }

  Future<void> _toggleConsumed(bool value) async {
    if (_busy) return;

    final fecha = widget.item.fechaPlanificada;
    if (fecha == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo determinar la fecha del plan item.')),
      );
      return;
    }

    if (!value) {
      final ok = await _confirmUndo();
      if (!ok) return;
    }

    final api = Provider.of<ApiClient>(context, listen: false);

    // UI optimista: cambia de inmediato
    final prev = _checked;
    setState(() {
      _checked = value;
      _busy = true;
    });

    try {
      if (value) {
        // Marca consumido
        await api.consumptionApi.markConsumed(
          planItemId: widget.item.planItemId,
          fecha: fecha,
        );
      } else {
        // Desmarca (borra registro)
        await api.consumptionApi.undoConsumed(
          planItemId: widget.item.planItemId,
          fecha: fecha,
        );
      }

      // Opcional pero recomendado: recarga para asegurar consistencia total del checklist.
      await widget.onPlanChanged();
    } catch (e) {
      // Revierte si falla y muestra error friendly
      final err = ApiError.from(e);
      if (mounted) {
        setState(() => _checked = prev);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    final icon = switch (item.tipoComida.toLowerCase()) {
      'desayuno' => Icons.wb_sunny_outlined,
      'almuerzo' => Icons.restaurant_outlined,
      'cena' => Icons.nights_stay_outlined,
      _ => Icons.fastfood_outlined,
    };

    final defaultAsset = switch (item.tipoComida) {
      'Desayuno' => 'assets/images/default_breakfast.png',
      'Almuerzo' => 'assets/images/default_lunch.png',
      'Cena' => 'assets/images/default_dinner.png',
      _ => 'assets/images/default_snack.png',
    };

    final imageUrl = item.imagenUrl;

    return InkWell(
      // Mantén tu navegación a detalle si ya la tenías aquí.
      onTap: () async {
        final res = await Navigator.pushNamed(
          context,
          RecipeDetailPage.route,
          arguments: RecipeDetailPageArgs(
            planItemId: item.planItemId,
            recipeId: item.recipeId,
            recipeNombre: item.recipeNombre,
            imagenUrl: item.imagenUrl,
            consumido: item.consumido,
            fechaPlanificada: item.fechaPlanificada!
                .toIso8601String()
                .split('T')
                .first,
          ),
        );

        // Si el detalle devolvió true, recarga latest plan
        if (res == true) {
          await widget.onPlanChanged();
        }
      },

      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 56,
                height: 56,
                child: (imageUrl != null && imageUrl.trim().isNotEmpty)
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Image.asset(defaultAsset, fit: BoxFit.cover),
                      )
                    : Image.asset(defaultAsset, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        item.tipoComida,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.recipeNombre,
                    style: const TextStyle(fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // ID receta como ya lo tenías
            Text('#${item.recipeId}', style: const TextStyle(fontSize: 12)),

            const SizedBox(width: 10),

            // Checkbox checklist
            SizedBox(
              width: 42,
              child: IgnorePointer(
                ignoring: _busy,
                child: Checkbox(
                  value: _checked,
                  onChanged: (v) {
                    if (v == null) return;
                    _toggleConsumed(v);
                  },
                ),
              ),
            ),

            if (_busy)
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
