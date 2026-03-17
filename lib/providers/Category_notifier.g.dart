// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'Category_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CategoryNotifier)
final categoryProvider = CategoryNotifierProvider._();

final class CategoryNotifierProvider
    extends $AsyncNotifierProvider<CategoryNotifier, List<Category>> {
  CategoryNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'categoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$categoryNotifierHash();

  @$internal
  @override
  CategoryNotifier create() => CategoryNotifier();
}

String _$categoryNotifierHash() => r'e777873932384c7d8b4099b4a9073857c9cdf64f';

abstract class _$CategoryNotifier extends $AsyncNotifier<List<Category>> {
  FutureOr<List<Category>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Category>>, List<Category>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<List<Category>>, List<Category>>,
        AsyncValue<List<Category>>,
        Object?,
        Object?>;
    element.handleCreate(ref, build);
  }
}
