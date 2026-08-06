import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../authorization/application/providers/authorization_providers.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../domain/entities/category.dart';
import '../providers/club_providers.dart';
import '../widgets/category_form.dart';

class CategoryFormPage extends ConsumerStatefulWidget {
  final String clubId;
  final String? categoryId;

  const CategoryFormPage({super.key, required this.clubId, this.categoryId});

  @override
  ConsumerState<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends ConsumerState<CategoryFormPage> {
  final _formKey = GlobalKey<CategoryFormState>();
  bool _saving = false;
  Category? _loadedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.categoryId != null) _loadCategory();
  }

  Future<void> _loadCategory() async {
    final repo = ref.read(categoryRepositoryProvider);
    final category = await repo.getById(_tenant(), widget.categoryId!);
    if (mounted) setState(() => _loadedCategory = category);
  }

  String _tenant() =>
      ref.read(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));

  Future<void> _save() async {
    final categoryData = _formKey.currentState?.save(widget.clubId);
    if (categoryData == null) return;

    setState(() => _saving = true);
    try {
      if (widget.categoryId == null) {
        await ref
            .read(categoryListProvider.notifier)
            .createCategory(categoryData);
      } else {
        await ref
            .read(categoryListProvider.notifier)
            .updateCategory(categoryData);
      }
      if (mounted) context.pop();
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.categoryId != null;
    final isLoadingEdit = isEdit && _loadedCategory == null;

    return SBScaffold(
      appBar: SBAppBar(
        title: Text(isEdit ? 'Editar Categoría' : 'Nueva Categoría'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body:
          isLoadingEdit
              ? const SBLoading()
              : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      child: CategoryForm(
                        key: _formKey,
                        initialCategory: _loadedCategory,
                        organizationId: _tenant(),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _saving ? null : () => context.pop(),
                              child: const Text('Cancelar'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: FilledButton(
                              onPressed: _saving ? null : _save,
                              child:
                                  _saving
                                      ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                      : const Text('Guardar'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
