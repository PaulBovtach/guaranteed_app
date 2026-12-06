import 'package:flutter_test/flutter_test.dart';
import 'package:guaranteed_app/core/models/purchase.dart';
import 'package:guaranteed_app/core/repositories/purchase_repository.dart';
import 'package:guaranteed_app/core/storage/settings_storage.dart';
import 'package:guaranteed_app/features/purchases/bloc/create_purchase_bloc.dart';
import 'package:guaranteed_app/features/purchases/bloc/purchases_bloc.dart';
import 'package:guaranteed_app/features/purchases/bloc/update_purchase_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PurchasesState> _next(
  PurchasesBloc bloc,
  bool Function(PurchasesState) test,
) => bloc.stream.firstWhere(test);

void main() {
  late SettingsStorage settings;
  late PurchasesBloc bloc;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = await SettingsStorage.create();
    bloc = PurchasesBloc(
      MockPurchaseRepository(latency: Duration.zero),
      settings,
    );
  });

  tearDown(() => bloc.close());

  test('loads list and deletes a purchase', () async {
    bloc.add(const PurchasesRequested());
    var state = await _next(bloc, (s) => s.status == PurchasesStatus.success);
    expect(state.items, hasLength(6));

    bloc.add(const PurchaseDeleted('1'));
    state = await _next(bloc, (s) => !s.isSaving && s.items.length == 5);
    expect(state.byId('1'), isNull);
  });

  test('CreatePurchaseBloc and UpdatePurchaseBloc emit success', () async {
    final repo = MockPurchaseRepository(latency: Duration.zero);
    final create = CreatePurchaseBloc(repo);
    create.add(
      CreatePurchaseSubmitted(
        Purchase(
          id: '',
          name: 'iPad Air',
          store: 'Apple',
          purchaseDate: DateTime.now(),
          warrantyMonths: 12,
          category: PurchaseCategory.electronics,
          price: 599,
        ),
      ),
    );
    await expectLater(
      create.stream,
      emitsInOrder([
        isA<PurchaseCreatingState>(),
        isA<PurchaseCreateSuccessState>(),
      ]),
    );
    final created = (create.state as PurchaseCreateSuccessState).purchase;
    expect(created.id, isNotEmpty);

    final update = UpdatePurchaseBloc(repo);
    update.add(UpdatePurchaseSubmitted(created.copyWith(name: 'iPad Pro')));
    await expectLater(
      update.stream,
      emitsInOrder([
        isA<PurchaseUpdatingState>(),
        isA<PurchaseUpdateSuccessState>(),
      ]),
    );
    expect((await repo.fetchAll()).last.name, 'iPad Pro');
    await create.close();
    await update.close();
  });

  test('search and active filter; filter is persisted', () async {
    bloc.add(const PurchasesRequested());
    await _next(bloc, (s) => s.status == PurchasesStatus.success);

    bloc.add(const SearchQueryChanged('iphone'));
    var state = await _next(bloc, (s) => s.query == 'iphone');
    expect(state.visible.map((p) => p.name), ['iPhone 15 Pro']);

    bloc.add(const SearchQueryChanged(''));
    bloc.add(const ActiveOnlyToggled(true));
    state = await _next(bloc, (s) => s.activeOnly && s.query.isEmpty);
    expect(state.visible.every((p) => p.isActive), isTrue);
    expect(settings.activeOnly, isTrue);
  });
}
