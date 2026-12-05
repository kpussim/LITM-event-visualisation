class EventModel {
  final String id;
  final String title;
  final String date;
  final String time;
  final String location;
  final String city;
  final String category;
  final String description;
  final String organizer;

  EventModel({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.location,
    required this.city,
    required this.category,
    required this.description,
    required this.organizer,
  });

  factory EventModel.fromMap(String id, Map<String, dynamic> data) {
    return EventModel(
      id: id,
      title: data['title'] ?? 'Untitled Event',
      date: data['date'] ?? 'TBD',
      time: data['time'] ?? '7:00 PM',
      location: data['location'] ?? 'Local Venue',
      city: data['city'] ?? '',
      category: data['category'] ?? 'Community',
      description: data['description'] ?? 'Join us for this local event!',
      organizer: data['organizer'] ?? 'City Events Host',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'date': date,
      'time': time,
      'location': location,
      'city': city,
      'category': category,
      'description': description,
      'organizer': organizer,
    };
  }
}