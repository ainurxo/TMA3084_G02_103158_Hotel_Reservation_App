import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tma3084_g02_103158_hotel_reservation_app/room_type.dart';

void main() {
  test('RoomType constructor sets fields and defaults isExpanded to false', () {
    final room = RoomType(
      preference: RoomPreference.single,
      name: 'Single Room',
      icon: Icons.single_bed,
      description: '1 guest, 1x single bed. RM 210 per night.',
    );

    expect(room.preference, RoomPreference.single);
    expect(room.name, 'Single Room');
    expect(room.icon, Icons.single_bed);
    expect(room.description, '1 guest, 1x single bed. RM 210 per night.');
    expect(room.isExpanded, isFalse);
  });

  test('buildRooms creates all three rooms and expands only the preferred one', () {
    final rooms = buildRooms(RoomPreference.double);

    expect(rooms, hasLength(3));
    expect(rooms[0].isExpanded, isFalse);
    expect(rooms[1].isExpanded, isTrue);
    expect(rooms[2].isExpanded, isFalse);
  });
}