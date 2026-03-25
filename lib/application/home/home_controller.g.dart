// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$userStreamHash() => r'37414f693af949bcff2d000b731357c66388241f';

/// See also [userStream].
@ProviderFor(userStream)
final userStreamProvider =
    AutoDisposeStreamProvider<Map<String, dynamic>?>.internal(
  userStream,
  name: r'userStreamProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$userStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef UserStreamRef = AutoDisposeStreamProviderRef<Map<String, dynamic>?>;
String _$todayIntakeRecordsHash() =>
    r'9b30b4cdc168c6c0357517c0404406052bd1bfcf';

/// See also [todayIntakeRecords].
@ProviderFor(todayIntakeRecords)
final todayIntakeRecordsProvider =
    AutoDisposeStreamProvider<List<IntakeRecord>>.internal(
  todayIntakeRecords,
  name: r'todayIntakeRecordsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$todayIntakeRecordsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef TodayIntakeRecordsRef
    = AutoDisposeStreamProviderRef<List<IntakeRecord>>;
String _$todayTotalGramHash() => r'721af153e20de01237c6e4a114da6b52c8a4ff87';

/// See also [todayTotalGram].
@ProviderFor(todayTotalGram)
final todayTotalGramProvider = AutoDisposeProvider<double>.internal(
  todayTotalGram,
  name: r'todayTotalGramProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$todayTotalGramHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef TodayTotalGramRef = AutoDisposeProviderRef<double>;
String _$targetProteinGramHash() => r'ddce9d2f017c93506e0e329c96a0f1dcfcc67089';

/// See also [targetProteinGram].
@ProviderFor(targetProteinGram)
final targetProteinGramProvider = AutoDisposeProvider<double>.internal(
  targetProteinGram,
  name: r'targetProteinGramProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$targetProteinGramHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef TargetProteinGramRef = AutoDisposeProviderRef<double>;
String _$userProfileHash() => r'7fbbcf622a7aa465e2a4078c9e56669014582b55';

/// See also [userProfile].
@ProviderFor(userProfile)
final userProfileProvider = AutoDisposeProvider<UserProfile?>.internal(
  userProfile,
  name: r'userProfileProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$userProfileHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef UserProfileRef = AutoDisposeProviderRef<UserProfile?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
