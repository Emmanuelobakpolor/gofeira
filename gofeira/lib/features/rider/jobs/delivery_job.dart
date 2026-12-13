/// One stop on a delivery: a market pickup or the customer drop-off.
class JobStop {
  const JobStop({required this.name, required this.area, required this.detail});

  final String name;
  final String area;

  /// What to collect there, or the delivery note.
  final String detail;
}

class JobItem {
  const JobItem({required this.name, required this.quantity, this.asset});

  final String name;
  final String quantity;

  /// Bundled illustration name, e.g. 'tomato'.
  final String? asset;
}

/// A delivery offered to, or taken by, the rider. Frontend mock.
class DeliveryJob {
  const DeliveryJob({
    required this.id,
    required this.pickups,
    required this.dropOff,
    required this.items,
    required this.recipientName,
    required this.recipientPhone,
    required this.handoverCode,
    required this.payout,
    required this.distanceKm,
    required this.etaMinutes,
  });

  final String id;
  final List<JobStop> pickups;
  final JobStop dropOff;
  final List<JobItem> items;
  final String recipientName;
  final String recipientPhone;

  /// Four digits the customer reads out at the door.
  final String handoverCode;
  final int payout;
  final double distanceKm;
  final int etaMinutes;

  /// "Ikeja"
  String get dropOffArea => dropOff.area;

  static const sample = DeliveryJob(
    id: 'GF-20481',
    pickups: [
      JobStop(
        name: 'Balogun Hub',
        area: 'Lagos Island',
        detail: 'Collect 2 crates of tomatoes',
      ),
      JobStop(
        name: 'Mile 12 Market',
        area: 'Ketu, Lagos',
        detail: 'Collect peppers and onions',
      ),
    ],
    dropOff: JobStop(
      name: '14 Adeniyi Jones Avenue',
      area: 'Ikeja',
      detail: 'Gate on the left, ask for Tade',
    ),
    items: [
      JobItem(name: 'Fresh tomatoes', quantity: '2 crates', asset: 'tomato'),
      JobItem(name: 'Red peppers', quantity: '1 basket', asset: 'pepper'),
      JobItem(name: 'Onions', quantity: '5 kg', asset: 'onion'),
    ],
    recipientName: 'Tade Bakare',
    recipientPhone: '+234 802 555 0147',
    handoverCode: '4821',
    payout: 4200,
    distanceKm: 12.4,
    etaMinutes: 38,
  );
}
