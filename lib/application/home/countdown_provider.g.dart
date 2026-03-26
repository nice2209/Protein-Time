// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'countdown_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$nextIntakeTimeHash() => r'5fac8bdc7e4a6045b692e054c48f57fdb21a82e5';

/// 다음 섭취 예정 시간 (null = 오늘 모두 완료 또는 스케줄 미설정)
///
/// Copied from [nextIntakeTime].
@ProviderFor(nextIntakeTime)
final nextIntakeTimeProvider = AutoDisposeProvider<DateTime?>.internal(
  nextIntakeTime,
  name: r'nextIntakeTimeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$nextIntakeTimeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef NextIntakeTimeRef = AutoDisposeProviderRef<DateTime?>;
String _$countdownStreamHash() => r'ee16385281c1ec655c20842e3d6c4af188bd4331';

/// 다음 섭취까지 남은 Duration 스트림 (1초마다 갱신)
///
/// Copied from [countdownStream].
@ProviderFor(countdownStream)
final countdownStreamProvider = AutoDisposeStreamProvider<Duration?>.internal(
  countdownStream,
  name: r'countdownStreamProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$countdownStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef CountdownStreamRef = AutoDisposeStreamProviderRef<Duration?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
