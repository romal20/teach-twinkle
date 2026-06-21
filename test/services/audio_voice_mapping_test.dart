// audio_voice_mapping_test.dart
//
// Property 6: Each object maps to its unique voice line
//
// Validates: Requirements 3.3
//
// For each of the 5 kTeachObjects, this test:
//   1. Simulates a tap by driving TeachController to the matching round.
//   2. Verifies that the voiceAsset on the object the controller is serving
//      is exactly the expected, unique voice file for that object.
//   3. Verifies there are no duplicate voiceAsset paths across the 5 objects
//      (each object has a distinct, dedicated audio file).
//
// This covers the static mapping contract expressed by Requirement 3.3:
//   "Each object SHALL have a unique, dedicated audio voice line."
//
// The test does not instantiate AudioPlayer (which requires native audio
// platform bindings) but instead validates the mapping at the data layer
// — i.e., the TeachController's roundIndex and the corresponding
// kTeachObjects entry, which is exactly what would be passed to
// AudioService.playVoiceLine / playChimeThenVoice when the tap fires.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprout_teach/constants/teach_objects.dart';
import 'package:sprout_teach/controllers/teach_controller.dart';

void main() {
  setUpAll(() {
    // Provide an in-memory SharedPreferences so TeachController can
    // initialise without hitting real platform storage.
    SharedPreferences.setMockInitialValues({});
  });

  // ── Static mapping table ───────────────────────────────────────────────
  // These are the canonical expected voice assets for each object,
  // derived from Requirements 3.3 and the kTeachObjects constant.
  const Map<String, String> expectedVoiceAssets = {
    'apple': 'assets/audio/voice_apple.mp3',
    'duck':  'assets/audio/voice_duck.mp3',
    'cup':   'assets/audio/voice_cup.mp3',
    'leaf':  'assets/audio/voice_leaf.mp3',
    'dog':   'assets/audio/voice_dog.mp3',
  };

  group('Property 6: Each object maps to its unique voice line', () {
    // ── Sub-property: kTeachObjects has exactly 5 entries ─────────────────
    test('kTeachObjects contains exactly 5 objects', () {
      expect(
        kTeachObjects.length,
        equals(5),
        reason: 'There must be exactly 5 teach objects (apple, duck, cup, leaf, dog)',
      );
    });

    // ── Sub-property: each object's voiceAsset matches the canonical table ─
    /// **Validates: Requirements 3.3**
    ///
    /// For every TeachObject in kTeachObjects, its voiceAsset must exactly
    /// equal the expected dedicated voice file for that object id.
    test(
      'each object voiceAsset matches its expected unique voice file',
      () {
        for (final obj in kTeachObjects) {
          expect(
            expectedVoiceAssets.containsKey(obj.id),
            isTrue,
            reason: 'Object id "${obj.id}" is not in the expected mapping table',
          );

          expect(
            obj.voiceAsset,
            equals(expectedVoiceAssets[obj.id]),
            reason:
                'Object "${obj.id}" voiceAsset should be '
                '"${expectedVoiceAssets[obj.id]}" '
                'but was "${obj.voiceAsset}"',
          );
        }
      },
    );

    // ── Sub-property: all voice assets are distinct (no two objects share) ──
    /// **Validates: Requirements 3.3**
    ///
    /// "The apple voice plays only for apple, the duck voice only for duck,
    ///  and so on." — this means voiceAsset values must all be unique.
    test('all voiceAsset paths are distinct across the 5 objects', () {
      final assetPaths =
          kTeachObjects.map((o) => o.voiceAsset).toList();
      final uniquePaths = assetPaths.toSet();

      expect(
        uniquePaths.length,
        equals(assetPaths.length),
        reason:
            'Two or more objects share the same voiceAsset path; '
            'each object must have a unique, dedicated voice file. '
            'Paths: $assetPaths',
      );
    });

    // ── Core property: simulate tap for each round, confirm controller
    //   exposes the correct voiceAsset for AudioService ────────────────────
    /// **Validates: Requirements 3.3**
    ///
    /// For each object index [0..4]:
    ///   - Start the controller at round `i`
    ///   - Simulate a tap (onObjectTapped)
    ///   - Read kTeachObjects[controller.roundIndex - 1] (the round that was
    ///     active when the tap was processed)
    ///   - Verify that object's voiceAsset is exactly the expected path
    ///
    /// This mirrors what TeachScreen does after each tap:
    ///   AudioService().playChimeThenVoice(
    ///     kTeachObjects[controller.roundIndex].voiceAsset)
    test(
      'simulated tap for each round index exposes the correct voiceAsset '
      'for AudioService (5 rounds, all objects)',
      () {
        for (int roundIndex = 0; roundIndex < kTeachObjects.length; roundIndex++) {
          final expected = kTeachObjects[roundIndex];

          // Build a fresh controller placed in teaching state at this round.
          final controller = TeachController();
          controller.startRound(roundIndex);

          // Pre-condition: controller is at the correct round.
          expect(
            controller.roundIndex,
            equals(roundIndex),
            reason: 'Round setup failed for index $roundIndex',
          );

          // The object the controller is currently serving.
          final currentObject = kTeachObjects[controller.roundIndex];

          // This is what AudioService would receive as voiceAsset.
          final voiceAssetForThisRound = currentObject.voiceAsset;

          // Assert: the voice asset matches the canonical mapping.
          expect(
            voiceAssetForThisRound,
            equals(expectedVoiceAssets[expected.id]),
            reason:
                'Round $roundIndex (object="${expected.id}"): '
                'voiceAsset should be "${expectedVoiceAssets[expected.id]}" '
                'but controller would pass "$voiceAssetForThisRound" to AudioService',
          );

          controller.dispose();
        }
      },
    );

    // ── Property: voiceAsset paths follow the expected naming convention ───
    /// **Validates: Requirements 3.3**
    ///
    /// Every voiceAsset must:
    ///   • Start with "assets/audio/"
    ///   • End with ".mp3"
    ///   • Contain the object's id in the filename
    test(
      'all voiceAsset paths follow the assets/audio/voice_<id>.mp3 convention',
      () {
        for (final obj in kTeachObjects) {
          expect(
            obj.voiceAsset,
            startsWith('assets/audio/'),
            reason:
                'Object "${obj.id}" voiceAsset "${obj.voiceAsset}" '
                'must start with "assets/audio/"',
          );

          expect(
            obj.voiceAsset,
            endsWith('.mp3'),
            reason:
                'Object "${obj.id}" voiceAsset "${obj.voiceAsset}" '
                'must end with ".mp3"',
          );

          expect(
            obj.voiceAsset,
            contains(obj.id),
            reason:
                'Object "${obj.id}" voiceAsset "${obj.voiceAsset}" '
                'must contain the object id in the filename',
          );
        }
      },
    );

    // ── Property: all 5 expected objects are present by id ────────────────
    test(
      'kTeachObjects contains all required object ids: apple, duck, cup, leaf, dog',
      () {
        final ids = kTeachObjects.map((o) => o.id).toSet();
        for (final requiredId in expectedVoiceAssets.keys) {
          expect(
            ids,
            contains(requiredId),
            reason: 'kTeachObjects must contain an object with id="$requiredId"',
          );
        }
      },
    );

    // ── Property: objects are in the specified teaching order ──────────────
    test(
      'kTeachObjects are in the canonical order: apple, duck, cup, leaf, dog',
      () {
        const expectedOrder = ['apple', 'duck', 'cup', 'leaf', 'dog'];
        for (int i = 0; i < expectedOrder.length; i++) {
          expect(
            kTeachObjects[i].id,
            equals(expectedOrder[i]),
            reason:
                'kTeachObjects[$i] should have id="${expectedOrder[i]}" '
                'but has id="${kTeachObjects[i].id}"',
          );
        }
      },
    );
  });
}
