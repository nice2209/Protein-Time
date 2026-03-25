// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intake_records_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$selectedDateRecordsHash() =>
    r'570ded328dfe678a315482e1e4b96a9f16ab11bb';

/// See also [selectedDateRecords].
@ProviderFor(selectedDateRecords)
final selectedDateRecordsProvider =
    AutoDisposeStreamProvider<List<IntakeRecord>>.internal(
  selectedDateRecords,
  name: r'selectedDateRecordsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$selectedDateRecordsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef SelectedDateRecordsRef
    = AutoDisposeStreamProviderRef<List<IntakeRecord>>;
String _$selectedDateHash() => r'88685e2ffd32fee08ebddec98b45527bee8724df';

/// See also [SelectedDate].
@ProviderFor(SelectedDate)
final selectedDateProvider =
    AutoDisposeNotifierProvider<SelectedDate, DateTime>.internal(
  SelectedDate.new,
  name: r'selectedDateProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$selectedDateHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$SelectedDate = AutoDisposeNotifier<DateTime>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
