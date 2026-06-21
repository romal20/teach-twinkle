import 'dart:math';
import 'package:flutter/material.dart';
import '../models/teach_object.dart';

// ── Full catalog of 50+ child-friendly objects ──────────────────────────────
// Each object uses a large emoji as its visual — no image API needed.
// cardColor gives each card a warm, distinct tint for visual variety.

const List<TeachObject> kObjectCatalog = [
  // ── Food ──────────────────────────────────────────────────────────────────
  TeachObject(id: 'apple',      label: 'Apple',      emoji: '🍎', assetPath: 'assets/images/obj_apple.png', voiceAsset: 'assets/audio/voice_apple.mp3', cardColor: Color(0xFFFFEBEE)),
  TeachObject(id: 'banana',     label: 'Banana',     emoji: '🍌', cardColor: Color(0xFFFFFDE7)),
  TeachObject(id: 'orange',     label: 'Orange',     emoji: '🍊', cardColor: Color(0xFFFFF3E0)),
  TeachObject(id: 'strawberry', label: 'Strawberry', emoji: '🍓', cardColor: Color(0xFFFFEBEE)),
  TeachObject(id: 'grapes',     label: 'Grapes',     emoji: '🍇', cardColor: Color(0xFFF3E5F5)),
  TeachObject(id: 'watermelon', label: 'Watermelon', emoji: '🍉', cardColor: Color(0xFFE8F5E9)),
  TeachObject(id: 'carrot',     label: 'Carrot',     emoji: '🥕', cardColor: Color(0xFFFFF3E0)),
  TeachObject(id: 'cake',       label: 'Cake',       emoji: '🎂', cardColor: Color(0xFFFCE4EC)),
  TeachObject(id: 'cookie',     label: 'Cookie',     emoji: '🍪', cardColor: Color(0xFFFFF8E1)),
  TeachObject(id: 'icecream',   label: 'Ice Cream',  emoji: '🍦', cardColor: Color(0xFFE3F2FD)),

  // ── Animals ───────────────────────────────────────────────────────────────
  TeachObject(id: 'dog',        label: 'Dog',        emoji: '🐶', assetPath: 'assets/images/obj_dog.png',  voiceAsset: 'assets/audio/voice_dog.mp3',  cardColor: Color(0xFFFFF8E1)),
  TeachObject(id: 'cat',        label: 'Cat',        emoji: '🐱', cardColor: Color(0xFFFCE4EC)),
  TeachObject(id: 'duck',       label: 'Duck',       emoji: '🦆', assetPath: 'assets/images/obj_duck.png', voiceAsset: 'assets/audio/voice_duck.mp3', cardColor: Color(0xFFFFFDE7)),
  TeachObject(id: 'rabbit',     label: 'Rabbit',     emoji: '🐰', cardColor: Color(0xFFF3E5F5)),
  TeachObject(id: 'fish',       label: 'Fish',       emoji: '🐟', cardColor: Color(0xFFE3F2FD)),
  TeachObject(id: 'bird',       label: 'Bird',       emoji: '🐦', cardColor: Color(0xFFE8F5E9)),
  TeachObject(id: 'butterfly',  label: 'Butterfly',  emoji: '🦋', cardColor: Color(0xFFE8EAF6)),
  TeachObject(id: 'frog',       label: 'Frog',       emoji: '🐸', cardColor: Color(0xFFE8F5E9)),
  TeachObject(id: 'elephant',   label: 'Elephant',   emoji: '🐘', cardColor: Color(0xFFEDE7F6)),
  TeachObject(id: 'lion',       label: 'Lion',       emoji: '🦁', cardColor: Color(0xFFFFF8E1)),

  // ── Nature ────────────────────────────────────────────────────────────────
  TeachObject(id: 'leaf',       label: 'Leaf',       emoji: '🍃', assetPath: 'assets/images/obj_leaf.png', voiceAsset: 'assets/audio/voice_leaf.mp3', cardColor: Color(0xFFE8F5E9)),
  TeachObject(id: 'flower',     label: 'Flower',     emoji: '🌸', cardColor: Color(0xFFFCE4EC)),
  TeachObject(id: 'tree',       label: 'Tree',       emoji: '🌳', cardColor: Color(0xFFE8F5E9)),
  TeachObject(id: 'cloud',      label: 'Cloud',      emoji: '☁️',  cardColor: Color(0xFFE3F2FD)),
  TeachObject(id: 'sun',        label: 'Sun',        emoji: '☀️',  cardColor: Color(0xFFFFFDE7)),
  TeachObject(id: 'moon',       label: 'Moon',       emoji: '🌙', cardColor: Color(0xFFEDE7F6)),
  TeachObject(id: 'rainbow',    label: 'Rainbow',    emoji: '🌈', cardColor: Color(0xFFE8EAF6)),
  TeachObject(id: 'mushroom',   label: 'Mushroom',   emoji: '🍄', cardColor: Color(0xFFFFEBEE)),
  TeachObject(id: 'snowflake',  label: 'Snowflake',  emoji: '❄️',  cardColor: Color(0xFFE3F2FD)),
  TeachObject(id: 'fire',       label: 'Fire',       emoji: '🔥', cardColor: Color(0xFFFBE9E7)),

  // ── Vehicles ──────────────────────────────────────────────────────────────
  TeachObject(id: 'car',        label: 'Car',        emoji: '🚗', cardColor: Color(0xFFE8EAF6)),
  TeachObject(id: 'bus',        label: 'Bus',        emoji: '🚌', cardColor: Color(0xFFFFF8E1)),
  TeachObject(id: 'train',      label: 'Train',      emoji: '🚂', cardColor: Color(0xFFFFEBEE)),
  TeachObject(id: 'boat',       label: 'Boat',       emoji: '⛵', cardColor: Color(0xFFE3F2FD)),
  TeachObject(id: 'airplane',   label: 'Airplane',   emoji: '✈️',  cardColor: Color(0xFFE8EAF6)),
  TeachObject(id: 'bicycle',    label: 'Bicycle',    emoji: '🚲', cardColor: Color(0xFFE8F5E9)),
  TeachObject(id: 'rocket',     label: 'Rocket',     emoji: '🚀', cardColor: Color(0xFFEDE7F6)),
  TeachObject(id: 'helicopter', label: 'Helicopter', emoji: '🚁', cardColor: Color(0xFFE3F2FD)),

  // ── Household ─────────────────────────────────────────────────────────────
  TeachObject(id: 'cup',        label: 'Cup',        emoji: '☕', assetPath: 'assets/images/obj_cup.png',  voiceAsset: 'assets/audio/voice_cup.mp3',  cardColor: Color(0xFFFFF8E1)),
  TeachObject(id: 'book',       label: 'Book',       emoji: '📚', cardColor: Color(0xFFE8EAF6)),
  TeachObject(id: 'ball',       label: 'Ball',       emoji: '⚽', cardColor: Color(0xFFE8F5E9)),
  TeachObject(id: 'chair',      label: 'Chair',      emoji: '🪑', cardColor: Color(0xFFFFF8E1)),
  TeachObject(id: 'hat',        label: 'Hat',        emoji: '🎩', cardColor: Color(0xFFEDE7F6)),
  TeachObject(id: 'shoe',       label: 'Shoe',       emoji: '👟', cardColor: Color(0xFFE8EAF6)),
  TeachObject(id: 'clock',      label: 'Clock',      emoji: '🕐', cardColor: Color(0xFFF3E5F5)),
  TeachObject(id: 'key',        label: 'Key',        emoji: '🔑', cardColor: Color(0xFFFFF8E1)),
  TeachObject(id: 'umbrella',   label: 'Umbrella',   emoji: '☂️',  cardColor: Color(0xFFE3F2FD)),
  TeachObject(id: 'balloon',    label: 'Balloon',    emoji: '🎈', cardColor: Color(0xFFFFEBEE)),
  TeachObject(id: 'kite',       label: 'Kite',       emoji: '🪁', cardColor: Color(0xFFE8EAF6)),
  TeachObject(id: 'drum',       label: 'Drum',       emoji: '🥁', cardColor: Color(0xFFFCE4EC)),
];

// ── Session object picker ─────────────────────────────────────────────────────

/// Returns 5 unique randomly-shuffled objects for one play session.
/// Called at the start of each session so every play feels fresh.
List<TeachObject> pickSessionObjects({int? seed}) {
  final rng = seed != null ? Random(seed) : Random();
  final shuffled = List<TeachObject>.from(kObjectCatalog)..shuffle(rng);
  return shuffled.take(5).toList();
}

// ── Legacy constant — kept so any existing references still compile ───────────
// Points to the same catalog but always picks the first 5 (deterministic).
final List<TeachObject> kTeachObjects = pickSessionObjects(seed: 0);
