import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Single source of truth for supported cities across onboarding and switching
  static const List<String> supportedCities = [
    'New York',
    'San Diego',
    'Tallinn',
    'London',
    'San Francisco',
    'Sao Paolo',
  ];

  // Stream the current user's profile document
  Stream<DocumentSnapshot> streamUserProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  // Save or update user's city (strictly validated against supportedCities)
  Future<void> saveUserCity(String uid, String city) async {
    final trimmed = city.trim();
    if (!supportedCities.contains(trimmed)) {
      throw ArgumentError('Unsupported city selected: $trimmed');
    }

    await _db.collection('users').doc(uid).set(
      {'city': trimmed},
      SetOptions(merge: true),
    );
  }

  // Toggle RSVP status for a city-specific event ID
  Future<void> toggleRsvp(
    String uid,
    String eventId,
    bool isCurrentlyRsvped,
  ) async {
    final userRef = _db.collection('users').doc(uid);
    if (isCurrentlyRsvped) {
      await userRef.update({
        'rsvps': FieldValue.arrayRemove([eventId]),
      });
    } else {
      await userRef.update({
        'rsvps': FieldValue.arrayUnion([eventId]),
      });
    }
  }

  // Normalize city names into slug keys (e.g., "New York" -> "new_york")
  String _normalizeCityKey(String city) {
    return city.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');
  }

  // Fetch 3 events specifically scoped to the selected city
  Future<List<EventModel>> getNearbyEvents(String userCity) async {
    final cleanCity = userCity.trim();
    final cityKey = _normalizeCityKey(cleanCity);
    final eventsRef = _db.collection('events');

    final snapshot = await eventsRef
        .where('cityKey', isEqualTo: cityKey)
        .limit(3)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return snapshot.docs
          .map((doc) => EventModel.fromMap(doc.id, doc.data()))
          .toList();
    }

    // Seed 3 distinct events for this city if none exist yet
    final cityEvents = _buildEventsForCity(cleanCity, cityKey);
    if (cityEvents.isEmpty) return [];

    final batch = _db.batch();
    for (final event in cityEvents) {
      final data = event.toMap()..['cityKey'] = cityKey;
      batch.set(eventsRef.doc(event.id), data);
    }

    await batch.commit();
    return cityEvents;
  }

  // Curated real-venue events for each supported city
  List<EventModel> _buildEventsForCity(String city, String cityKey) {
    switch (cityKey) {
      case 'new_york':
        return [
          EventModel(
            id: '${cityKey}_1',
            title: 'SoHo Gallery After-Hours & Jazz',
            date: 'Saturday, Dec 12, 2026',
            time: '7:30 PM – 10:30 PM',
            location: '458 Broome St, SoHo, New York, NY',
            city: city,
            category: 'Art & Music',
            organizer: 'Lower Manhattan Arts Collective',
            description:
                'Live upright bass and saxophone set inside a contemporary loft gallery with complimentary espresso tonics and small bites.',
          ),
          EventModel(
            id: '${cityKey}_2',
            title: 'Bryant Park Winter Makers Pop-Up',
            date: 'Sunday, Dec 13, 2026',
            time: '12:00 PM – 6:00 PM',
            location: '42nd St & 6th Ave, Midtown, New York, NY',
            city: city,
            category: 'Market & Food',
            organizer: 'NYC Indie Craft Guild',
            description:
                'Browse handmade ceramics, small-batch hot chocolate, and local printmakers right beside the winter ice rink.',
          ),
          EventModel(
            id: '${cityKey}_3',
            title: 'Off-Broadway Midnight Comedy Showcase',
            date: 'Wednesday, Dec 16, 2026',
            time: '9:00 PM – 11:00 PM',
            location: '118 MacDougal St, Greenwich Village, New York, NY',
            city: city,
            category: 'Comedy & Theatre',
            organizer: 'Village Underground Stage',
            description:
                'A fast-paced lineup of NYC stand-up regulars and improv troupe guests in an intimate brick-walled basement club.',
          ),
        ];

      case 'san_diego':
        return [
          EventModel(
            id: '${cityKey}_1',
            title: 'Sunset Acoustic Sessions at Balboa',
            date: 'Saturday, Dec 12, 2026',
            time: '5:00 PM – 8:00 PM',
            location: '1549 El Prado, Balboa Park, San Diego, CA',
            city: city,
            category: 'Live Music',
            organizer: 'Pacific Coast Sound Collective',
            description:
                'Golden-hour indie folk performances in the Spanish Village courtyard with local Baja taco pop-ups.',
          ),
          EventModel(
            id: '${cityKey}_2',
            title: 'Little Italy Mercato & Night Bites',
            date: 'Sunday, Dec 13, 2026',
            time: '4:00 PM – 9:00 PM',
            location: '600 W Date St, Little Italy, San Diego, CA',
            city: city,
            category: 'Food & Culture',
            organizer: 'San Diego Culinary Guild',
            description:
                'Stroll the Piazza della Famiglia for wood-fired flatbreads, artisan gelato, and coastal olive oil tastings.',
          ),
          EventModel(
            id: '${cityKey}_3',
            title: 'Gaslamp Rooftop Cinema: Indie Shorts',
            date: 'Wednesday, Dec 16, 2026',
            time: '7:30 PM – 10:00 PM',
            location: '435 J St, Gaslamp Quarter, San Diego, CA',
            city: city,
            category: 'Film & Theatre',
            organizer: 'SoCal Independent Film Society',
            description:
                'Open-air screening of award-winning California short films followed by a director Q&A under the skyline.',
          ),
        ];

      case 'tallinn':
        return [
          EventModel(
            id: '${cityKey}_1',
            title: 'Telliskivi Creative City Winter Night Market',
            date: 'Saturday, Dec 12, 2026',
            time: '4:00 PM – 9:00 PM',
            location: 'Telliskivi 60a, Kalamaja, Tallinn',
            city: city,
            category: 'Design & Culture',
            organizer: 'Telliskivi Loomelinnak',
            description:
                'Explore Estonian Nordic design studios, warm spiced glögi stalls, and acoustic folk sets in Tallinn’s creative hub.',
          ),
          EventModel(
            id: '${cityKey}_2',
            title: 'Rotermann Quarter Culinary Tasting Walk',
            date: 'Sunday, Dec 13, 2026',
            time: '6:00 PM – 9:00 PM',
            location: 'Rotermanni 8, Kesklinn, Tallinn',
            city: city,
            category: 'Dining',
            organizer: 'Baltic Gastronomy Collective',
            description:
                'Guided evening tasting across three contemporary Nordic-Baltic kitchens tucked between historic limestone warehouses.',
          ),
          EventModel(
            id: '${cityKey}_3',
            title: 'Old Town Candlelight Chamber Concert',
            date: 'Wednesday, Dec 16, 2026',
            time: '7:00 PM – 8:45 PM',
            location: 'Pikk 26, Vanalinn, Tallinn',
            city: city,
            category: 'Music & Heritage',
            organizer: 'Tallinn Chamber Ensemble',
            description:
                'String quartet performance inside a 14th-century guild hall in the heart of Tallinn’s Old Town.',
          ),
        ];

      case 'london':
        return [
          EventModel(
            id: '${cityKey}_1',
            title: 'Southbank Thames-Side Jazz & Mulled Cider',
            date: 'Saturday, Dec 12, 2026',
            time: '7:00 PM – 10:00 PM',
            location: 'Belvedere Rd, South Bank, London SE1',
            city: city,
            category: 'Music & Dining',
            organizer: 'Thames Cultural Collective',
            description:
                'Live London brass and soul quartet overlooking the river with seasonal street food stalls.',
          ),
          EventModel(
            id: '${cityKey}_2',
            title: 'Shoreditch Brick Lane Indie Print & Book Fair',
            date: 'Sunday, Dec 13, 2026',
            time: '11:00 AM – 5:00 PM',
            location: '91 Brick Ln, Shoreditch, London E1',
            city: city,
            category: 'Art & Market',
            organizer: 'East London Makers',
            description:
                'Independent zines, risograph prints, specialty coffee roasters, and live vinyl DJs.',
          ),
          EventModel(
            id: '${cityKey}_3',
            title: 'West End Fringe One-Act Showcase',
            date: 'Wednesday, Dec 16, 2026',
            time: '8:00 PM – 10:00 PM',
            location: '28 Charing Cross Rd, Soho, London WC2H',
            city: city,
            category: 'Theatre',
            organizer: 'Soho Repertory Lab',
            description:
                'Three fast-paced contemporary plays staged in an intimate Soho studio theatre.',
          ),
        ];

      case 'san_francisco':
        return [
          EventModel(
            id: '${cityKey}_1',
            title: 'Ferry Building Twilight Tasting & Vinyl Set',
            date: 'Saturday, Dec 12, 2026',
            time: '6:00 PM – 9:30 PM',
            location: '1 Ferry Building, Embarcadero, San Francisco, CA',
            city: city,
            category: 'Food & Music',
            organizer: 'Bay Area Artisans',
            description:
                'Local sourdough, artisanal cheeses, and Bay-view ambient vinyl sets along the Embarcadero.',
          ),
          EventModel(
            id: '${cityKey}_2',
            title: 'Mission District Mural Walk & Espresso Pop-Up',
            date: 'Sunday, Dec 13, 2026',
            time: '1:00 PM – 4:00 PM',
            location: '24th St & Balmy Alley, Mission District, San Francisco, CA',
            city: city,
            category: 'Art & Culture',
            organizer: 'Mission Arts Coalition',
            description:
                'Guided walking tour of historic neighborhood murals followed by single-origin pour-overs.',
          ),
          EventModel(
            id: '${cityKey}_3',
            title: 'North Beach Jazz & Spoken Word Night',
            date: 'Wednesday, Dec 16, 2026',
            time: '8:00 PM – 10:30 PM',
            location: '478 Green St, North Beach, San Francisco, CA',
            city: city,
            category: 'Music & Literature',
            organizer: 'City Lights Lounge Collective',
            description:
                'Beat-inspired poetry readings backed by an upright bass and brushed snare trio.',
          ),
        ];

      case 'sao_paolo':
      case 'sao_paulo':
      case 'são_paulo':
        return [
          EventModel(
            id: '${cityKey}_1',
            title: 'Vila Madalena Bossa Nova & Caipirinha Night',
            date: 'Saturday, Dec 12, 2026',
            time: '8:00 PM – 11:30 PM',
            location: 'Rua Aspicuelta, 544, Vila Madalena, São Paulo',
            city: city,
            category: 'Music & Dining',
            organizer: 'Coletivo Paulista de Música',
            description:
                'Live acoustic samba-jazz trio in an open-air courtyard surrounded by street art murals and traditional Brazilian petiscos.',
          ),
          EventModel(
            id: '${cityKey}_2',
            title: 'Avenida Paulista Sunday Art & Design Fair',
            date: 'Sunday, Dec 13, 2026',
            time: '10:00 AM – 4:00 PM',
            location: 'Av. Paulista, 1578 (MASP Plaza), Bela Vista, São Paulo',
            city: city,
            category: 'Art & Market',
            organizer: 'Feira Criativa SP',
            description:
                'Browse independent Brazilian illustrators, ceramicists, and specialty coffee roasters while Avenida Paulista is closed to traffic.',
          ),
          EventModel(
            id: '${cityKey}_3',
            title: 'Pinheiros Experimental Theatre Showcase',
            date: 'Wednesday, Dec 16, 2026',
            time: '8:30 PM – 10:15 PM',
            location: 'Rua dos Pinheiros, 762, Pinheiros, São Paulo',
            city: city,
            category: 'Theatre',
            organizer: 'Companhia Teatro Aberto',
            description:
                'An intimate contemporary one-act drama staged in a converted industrial warehouse, followed by an audience discussion.',
          ),
        ];

      default:
        return [];
    }
  }
}