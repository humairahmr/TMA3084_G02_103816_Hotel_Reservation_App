import 'package:flutter/material.dart';
import 'package:hotel_reservation_app/room_type.dart';

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
  });

  final RoomPreference preferred;
  final int guests;
  final String checkIn;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  late final List<RoomType> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final guestText =
        widget.guests == 1 ? '1 guest' : '${widget.guests} guests';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Room'),
        centerTitle: true,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ANIMATION 3: summary card fades in when the screen opens
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 600),
            builder: (context, value, child) =>
                Opacity(opacity: value, child: child),
            child: Card(
              color: scheme.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.event),
                        const SizedBox(width: 8),
                        Text('Check-in ${widget.checkIn}'),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.group),
                        const SizedBox(width: 8),
                        Text(guestText),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ExpansionPanelList(
              expansionCallback: (int index, bool isExpanded) {
                // The callback gives the CURRENT state, so flip it.
                setState(() => _rooms[index].isExpanded = isExpanded);
              },
              children: _rooms.map<ExpansionPanel>((RoomType room) {
                return ExpansionPanel(
                  isExpanded: room.isExpanded,
                  canTapOnHeader: true,
                  headerBuilder: (BuildContext context, bool isExpanded) {
                    return ListTile(
                      leading: Icon(room.icon, color: scheme.primary),
                      title: Text(room.name),
                    );
                  },
                  body: ListTile(title: Text(room.description)),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
