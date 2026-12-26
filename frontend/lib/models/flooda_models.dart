import 'package:material_ui/material_ui.dart';
import '../theme/flooda_theme.dart';

enum AlertSeverity { safe, watch, warning, critical }

extension AlertSeverityX on AlertSeverity {
  String get label => switch (this) {
    AlertSeverity.safe => 'Safe',
    AlertSeverity.watch => 'Watch',
    AlertSeverity.warning => 'Warning',
    AlertSeverity.critical => 'Critical',
  };

  Color get color => switch (this) {
    AlertSeverity.safe => FloodaColors.safeEmerald,
    AlertSeverity.watch => FloodaColors.watchAmber,
    AlertSeverity.warning => FloodaColors.warningOrange,
    AlertSeverity.critical => FloodaColors.criticalRed,
  };

  IconData get icon => switch (this) {
    AlertSeverity.safe => Icons.verified_user_rounded,
    AlertSeverity.watch => Icons.visibility_rounded,
    AlertSeverity.warning => Icons.warning_amber_rounded,
    AlertSeverity.critical => Icons.crisis_alert_rounded,
  };
}

class FloodAlert {
  const FloodAlert({
    required this.id,
    required this.title,
    required this.zone,
    required this.description,
    required this.timeAgo,
    required this.severity,
    required this.waterLevelMeters,
  });

  final String id;
  final String title;
  final String zone;
  final String description;
  final String timeAgo;
  final AlertSeverity severity;
  final double waterLevelMeters;

  factory FloodAlert.fromJson(Map<String, dynamic> json) {
    final sevStr = (json['severity'] as String? ?? 'watch').toLowerCase();
    final severity = switch (sevStr) {
      'safe' => AlertSeverity.safe,
      'warning' => AlertSeverity.warning,
      'critical' => AlertSeverity.critical,
      _ => AlertSeverity.watch,
    };
    return FloodAlert(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      zone: json['zone'] as String? ?? '',
      description: json['description'] as String? ?? '',
      timeAgo: json['created_at'] as String? ?? 'Just now',
      severity: severity,
      waterLevelMeters:
          (json['water_level_meters'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'zone': zone,
    'description': description,
    'created_at': timeAgo,
    'severity': severity.name,
    'water_level_meters': waterLevelMeters,
  };
}

class ShelterLocation {
  const ShelterLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.occupied,
    required this.capacity,
    required this.hasMedical,
    required this.hasFoodWater,
    required this.isOpen,
  });

  final String id;
  final String name;
  final String address;
  final double distanceKm;
  final int occupied;
  final int capacity;
  final bool hasMedical;
  final bool hasFoodWater;
  final bool isOpen;

  double get occupancyRatio =>
      capacity == 0 ? 1.0 : (occupied / capacity).clamp(0.0, 1.0);

  int get availableBeds => (capacity - occupied).clamp(0, capacity);

  factory ShelterLocation.fromJson(Map<String, dynamic> json) {
    return ShelterLocation(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0.0,
      occupied: (json['occupied'] as num?)?.toInt() ?? 0,
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      hasMedical: json['has_medical'] as bool? ?? false,
      hasFoodWater: json['has_food_water'] as bool? ?? false,
      isOpen: json['is_open'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'distance_km': distanceKm,
    'occupied': occupied,
    'capacity': capacity,
    'has_medical': hasMedical,
    'has_food_water': hasFoodWater,
    'is_open': isOpen,
  };
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
  final bool isCompleted;

  ChecklistItem copyWith({bool? isCompleted}) {
    return ChecklistItem(
      id: id,
      title: title,
      subtitle: subtitle,
      category: category,
      icon: icon,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    final category = json['category'] as String? ?? 'Essentials';
    final icon = switch (category) {
      'Documents' => Icons.folder_special_rounded,
      'Power' => Icons.battery_charging_full_rounded,
      'Medical' => Icons.medical_services_rounded,
      'Home Safety' => Icons.build_rounded,
      'Evacuation' => Icons.alt_route_rounded,
      _ => Icons.water_drop_rounded,
    };
    return ChecklistItem(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      category: category,
      icon: icon,
      isCompleted: json['is_completed'] as bool? ?? false,
    );
  }
}

class EvacuationStep {
  const EvacuationStep({
    required this.stepNumber,
    required this.title,
    required this.detail,
    required this.icon,
  });

  final int stepNumber;
  final String title;
  final String detail;
  final IconData icon;
}

class PracticalExample {
  const PracticalExample({
    required this.title,
    required this.scenario,
    required this.action,
    required this.sourceTag,
    required this.icon,
  });

  final String title;
  final String scenario;
  final String action;
  final String sourceTag;
  final IconData icon;
}

class WaterHazardLevel {
  const WaterHazardLevel({
    required this.depth,
    required this.impact,
    required this.color,
  });

  final String depth;
  final String impact;
  final Color color;
}

class SafetyInstruction {
  const SafetyInstruction({
    required this.title,
    required this.detail,
    required this.icon,
    required this.color,
  });

  final String title;
  final String detail;
  final IconData icon;
  final Color color;
}

class EmergencyContact {
  const EmergencyContact({
    required this.name,
    required this.number,
    required this.role,
    required this.icon,
    required this.color,
  });

  final String name;
  final String number;
  final String role;
  final IconData icon;
  final Color color;
}

class SafetyArticle {
  const SafetyArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.category,
    required this.phase,
    required this.readTimeMinutes,
    required this.source,
    required this.tags,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String summary;
  final String content;
  final String category;
  final String phase;
  final int readTimeMinutes;
  final String source;
  final List<String> tags;
  final IconData icon;
  final Color color;

  factory SafetyArticle.fromJson(Map<String, dynamic> json) {
    final category = json['category'] as String? ?? 'Preparedness';
    final (icon, color) = switch (category) {
      'During Flood' => (
        Icons.warning_amber_rounded,
        FloodaColors.criticalRed,
      ),
      'Evacuation' => (Icons.alt_route_rounded, FloodaColors.oceanDeep),
      'Recovery' => (
        Icons.home_repair_service_rounded,
        FloodaColors.safeEmerald,
      ),
      'Health & Water' => (Icons.water_drop_rounded, FloodaColors.watchAmber),
      _ => (Icons.backpack_rounded, FloodaColors.hydroBlue),
    };
    final rawTags = json['tags'];
    final tags = rawTags is List
        ? rawTags.map((e) => e.toString()).toList()
        : (rawTags is String && rawTags.isNotEmpty
              ? rawTags.split(',').map((e) => e.trim()).toList()
              : <String>[]);

    return SafetyArticle(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      content: json['content'] as String? ?? '',
      category: category,
      phase: json['phase'] as String? ?? 'Before',
      readTimeMinutes: (json['read_time_minutes'] as num?)?.toInt() ?? 3,
      source: json['source'] as String? ?? 'Ready.gov',
      tags: tags,
      icon: icon,
      color: color,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'summary': summary,
    'content': content,
    'category': category,
    'phase': phase,
    'read_time_minutes': readTimeMinutes,
    'source': source,
    'tags': tags,
  };
}

class UserActivityEntry {
  const UserActivityEntry({
    required this.actionType,
    required this.detail,
    required this.timestamp,
  });

  final String actionType;
  final String detail;
  final String timestamp;

  factory UserActivityEntry.fromJson(Map<String, dynamic> json) {
    return UserActivityEntry(
      actionType: json['action_type'] as String? ?? 'activity',
      detail: json['detail'] as String? ?? '',
      timestamp: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'action_type': actionType,
    'detail': detail,
    'created_at': timestamp,
  };
}

class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.authorName,
    required this.zone,
    required this.category,
    required this.title,
    required this.message,
    required this.helpfulCount,
    required this.createdAt,
  });

  final int id;
  final String authorName;
  final String zone;
  final String category;
  final String title;
  final String message;
  final int helpfulCount;
  final String createdAt;

  CommunityPost copyWith({int? helpfulCount}) {
    return CommunityPost(
      id: id,
      authorName: authorName,
      zone: zone,
      category: category,
      title: title,
      message: message,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      createdAt: createdAt,
    );
  }

  factory CommunityPost.fromJson(Map<String, dynamic> json) {
    return CommunityPost(
      id: (json['id'] as num?)?.toInt() ?? 0,
      authorName: json['author_name'] as String? ?? 'Community Member',
      zone: json['zone'] as String? ?? '',
      category: json['category'] as String? ?? 'Safety Tip',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      helpfulCount: (json['helpful_count'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] as String? ?? 'Just now',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'author_name': authorName,
    'zone': zone,
    'category': category,
    'title': title,
    'message': message,
    'helpful_count': helpfulCount,
    'created_at': createdAt,
  };
}

class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class FamilySafetyPlan {
  const FamilySafetyPlan({
    required this.meetingPoint,
    required this.primaryRoute,
    required this.backupRoute,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
    required this.utilityNotes,
  });

  final String meetingPoint;
  final String primaryRoute;
  final String backupRoute;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String utilityNotes;

  static const FamilySafetyPlan empty = FamilySafetyPlan(
    meetingPoint: '',
    primaryRoute: '',
    backupRoute: '',
    emergencyContactName: '',
    emergencyContactPhone: '',
    utilityNotes: '',
  );

  int get completedFields {
    int count = 0;
    if (meetingPoint.trim().isNotEmpty) count++;
    if (primaryRoute.trim().isNotEmpty && backupRoute.trim().isNotEmpty) count++;
    if (emergencyContactName.trim().isNotEmpty &&
        emergencyContactPhone.trim().isNotEmpty) {
      count++;
    }
    if (utilityNotes.trim().isNotEmpty) count++;
    return count;
  }

  factory FamilySafetyPlan.fromJson(Map<String, dynamic> json) {
    return FamilySafetyPlan(
      meetingPoint: json['meeting_point'] as String? ?? '',
      primaryRoute: json['primary_route'] as String? ?? '',
      backupRoute: json['backup_route'] as String? ?? '',
      emergencyContactName: json['contact_name'] as String? ?? '',
      emergencyContactPhone: json['contact_phone'] as String? ?? '',
      utilityNotes: json['utility_notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'meeting_point': meetingPoint,
    'primary_route': primaryRoute,
    'backup_route': backupRoute,
    'contact_name': emergencyContactName,
    'contact_phone': emergencyContactPhone,
    'utility_notes': utilityNotes,
  };
}

class FloodaSampleData {
  FloodaSampleData._();

  static const List<FloodAlert> alerts = [
    FloodAlert(
      id: 'a1',
      title: 'River Basin Water Level Rising',
      zone: 'Zone B • East Riverbank',
      description:
          'Upstream gauge rose +0.45m in the last 2 hours. Low-lying roads may flood.',
      timeAgo: '8m ago',
      severity: AlertSeverity.warning,
      waterLevelMeters: 3.4,
    ),
    FloodAlert(
      id: 'a2',
      title: 'Flash Flood Emergency Advisory',
      zone: 'Zone A • Harbor District',
      description:
          'Heavy rainfall (>65 mm/hr) coinciding with high tide. Move vehicles to higher ground.',
      timeAgo: '24m ago',
      severity: AlertSeverity.critical,
      waterLevelMeters: 4.2,
    ),
    FloodAlert(
      id: 'a3',
      title: 'Storm Drain Maintenance Complete',
      zone: 'Zone C • Central Market',
      description:
          'Primary drainage pumps operating at 100% capacity. Water receding steadily.',
      timeAgo: '1h ago',
      severity: AlertSeverity.watch,
      waterLevelMeters: 1.8,
    ),
    FloodAlert(
      id: 'a4',
      title: 'North Ridge Reservoir Normal',
      zone: 'Zone D • North Ridge',
      description:
          'Spillway gates remain closed. Outflow within normal seasonal limits.',
      timeAgo: '3h ago',
      severity: AlertSeverity.safe,
      waterLevelMeters: 1.1,
    ),
  ];

  static const List<ShelterLocation> shelters = [
    ShelterLocation(
      id: 's1',
      name: 'Central High School Relief Camp',
      address: '142 Oakridge Ave, Zone C',
      distanceKm: 1.2,
      occupied: 145,
      capacity: 250,
      hasMedical: true,
      hasFoodWater: true,
      isOpen: true,
    ),
    ShelterLocation(
      id: 's2',
      name: 'St. Jude Community Hall',
      address: '88 Highland Rd, Zone D',
      distanceKm: 2.4,
      occupied: 92,
      capacity: 120,
      hasMedical: true,
      hasFoodWater: true,
      isOpen: true,
    ),
    ShelterLocation(
      id: 's3',
      name: 'Municipal Indoor Stadium',
      address: '15 Civic Center Blvd, Zone B',
      distanceKm: 3.8,
      occupied: 410,
      capacity: 500,
      hasMedical: true,
      hasFoodWater: true,
      isOpen: true,
    ),
    ShelterLocation(
      id: 's4',
      name: 'Harbor Youth Center',
      address: '4 Pier Road, Zone A',
      distanceKm: 4.5,
      occupied: 80,
      capacity: 80,
      hasMedical: false,
      hasFoodWater: true,
      isOpen: false,
    ),
  ];

  static const List<ChecklistItem> initialChecklist = [
    ChecklistItem(
      id: 'c1',
      title: '72-Hour Drinking Water (1 gal / person / day)',
      subtitle:
          'Ready.gov: Store 1 gallon (~3.8 L) per person per day for at least 3 days.',
      category: 'Essentials',
      icon: Icons.water_drop_rounded,
      isCompleted: true,
    ),
    ChecklistItem(
      id: 'c2',
      title: 'Waterproof Document Pouch & Small Cash',
      subtitle:
          'IDs, flood/home insurance copies, medical records, and emergency cash.',
      category: 'Documents',
      icon: Icons.folder_special_rounded,
      isCompleted: true,
    ),
    ChecklistItem(
      id: 'c3',
      title: '3-Day Non-Perishable Food & Can Opener',
      subtitle:
          'Ready-to-eat canned or dry foods plus a manual can opener.',
      category: 'Essentials',
      icon: Icons.inventory_2_rounded,
    ),
    ChecklistItem(
      id: 'c4',
      title: 'NOAA / Hand-Crank Radio, Flashlight & Power Bank',
      subtitle:
          'Battery or hand-crank weather radio, extra batteries, and phone chargers.',
      category: 'Power',
      icon: Icons.battery_charging_full_rounded,
    ),
    ChecklistItem(
      id: 'c5',
      title: 'First-Aid Kit & 7-Day Medications',
      subtitle:
          'Prescription medicines, bandages, antiseptic, ORS, and sanitation supplies.',
      category: 'Medical',
      icon: Icons.medical_services_rounded,
    ),
    ChecklistItem(
      id: 'c6',
      title: 'Multi-Tool, Whistle & Utility Shutoff Check',
      subtitle:
          'Wrench/pliers for gas & water valves; know main electrical breaker location.',
      category: 'Home Safety',
      icon: Icons.build_rounded,
    ),
    ChecklistItem(
      id: 'c7',
      title: '2 Mapped Evacuation Routes & Meeting Point',
      subtitle:
          'Identify two higher-ground routes away from floodplains and low bridges.',
      category: 'Evacuation',
      icon: Icons.alt_route_rounded,
    ),
  ];

  static const List<WaterHazardLevel> waterHazards = [
    WaterHazardLevel(
      depth: '6 inches (15 cm)',
      impact:
          'Fast-moving water can knock an adult off their feet and stall passenger cars.',
      color: FloodaColors.watchAmber,
    ),
    WaterHazardLevel(
      depth: '12 inches (30 cm)',
      impact:
          'Moving water can float and sweep away most passenger vehicles.',
      color: FloodaColors.warningOrange,
    ),
    WaterHazardLevel(
      depth: '18–24 inches',
      impact:
          'Flowing water can carry away larger vehicles including SUVs and trucks.',
      color: FloodaColors.criticalRed,
    ),
  ];

  static const List<EvacuationStep> evacuationSteps = [
    EvacuationStep(
      stepNumber: 1,
      title: 'Know Risk & Pre-Map 2 High-Ground Routes',
      detail:
          'Avoid low-lying roads, underpasses, and bridges prone to flash flooding.',
      icon: Icons.map_rounded,
    ),
    EvacuationStep(
      stepNumber: 2,
      title: 'Heed Official Evacuation Orders Immediately',
      detail:
          'Monitor local alerts and NOAA/weather radio; leave before roads flood.',
      icon: Icons.notifications_active_rounded,
    ),
    EvacuationStep(
      stepNumber: 3,
      title: 'Secure Utilities & Grab 72-Hour Go-Bag',
      detail:
          'Shut off main power/gas only if dry and safe. Take waterproof documents & kit.',
      icon: Icons.electrical_services_rounded,
    ),
    EvacuationStep(
      stepNumber: 4,
      title: 'Turn Around, Don\'t Drown®',
      detail:
          'Never drive around barricades. If your car stalls in rising water, abandon it and move to higher ground if safe.',
      icon: Icons.directions_car_filled_rounded,
    ),
  ];

  static const List<PracticalExample> practicalExamples = [
    PracticalExample(
      title: 'Family of 4: 72-Hour Water Sizing',
      scenario:
          'Preparing an emergency water supply for 4 people for 3 days without municipal tap water.',
      action:
          '4 people × 1 gallon/day × 3 days = 12 gallons (~45.5 L). Split into portable jugs plus 2 L grab-and-go bottles per backpack.',
      sourceTag: 'Ready.gov / FEMA',
      icon: Icons.calculate_rounded,
    ),
    PracticalExample(
      title: 'Flooded Street During Commute (~8 in)',
      scenario:
          'Moving water covers a familiar road up to curb height during heavy rain.',
      action:
          'Stop and turn around immediately. 6 in can stall cars and knock adults down; 12 in can float vehicles. Take your pre-mapped higher-ground detour.',
      sourceTag: 'NWS Turn Around, Don\'t Drown®',
      icon: Icons.flood_rounded,
    ),
    PracticalExample(
      title: '10-Minute Flash Flood Evacuation Drill',
      scenario:
          'A Flash Flood Warning is issued with 30 minutes before peak river surge.',
      action:
          'Grab your waterproof document pouch & 72-hour go-bags, switch off the dry main breaker, lock up, and head directly to the nearest open shelter.',
      sourceTag: 'Ready.gov / Red Cross',
      icon: Icons.timer_rounded,
    ),
  ];

  static const List<SafetyInstruction> duringFloodInstructions = [
    SafetyInstruction(
      title: 'Never Walk or Drive Through Floodwater',
      detail:
          '6 inches of moving water can knock an adult down; 12 inches can sweep away most cars. Turn Around, Don\'t Drown®.',
      icon: Icons.do_not_step_rounded,
      color: FloodaColors.criticalRed,
    ),
    SafetyInstruction(
      title: 'Avoid Submerged Electrical Equipment',
      detail:
          'Do not touch electrical panels, outlets, or appliances if standing in water or on wet floors.',
      icon: Icons.electrical_services_rounded,
      color: FloodaColors.warningOrange,
    ),
    SafetyInstruction(
      title: 'Move to Higher Ground Immediately',
      detail:
          'If water rises inside, move to an upper floor or safe high ground. Avoid closed attics without roof exit.',
      icon: Icons.stairs_rounded,
      color: FloodaColors.hydroBlue,
    ),
    SafetyInstruction(
      title: 'Avoid Contaminated Water Contact',
      detail:
          'Floodwater may contain sewage, chemicals, sharp debris, and hidden downed power lines.',
      icon: Icons.clean_hands_rounded,
      color: FloodaColors.watchAmber,
    ),
  ];

  static const List<SafetyInstruction> postFloodRecovery = [
    SafetyInstruction(
      title: 'Wait for Official All-Clear Before Returning',
      detail:
          'Return home only after authorities declare roads, bridges, and buildings structurally safe.',
      icon: Icons.verified_user_rounded,
      color: FloodaColors.safeEmerald,
    ),
    SafetyInstruction(
      title: 'Inspect Utilities & Prevent Mold (24–48 hrs)',
      detail:
          'Have professionals inspect gas/electrical systems before use. Dry and disinfect wet surfaces within 24–48 hours.',
      icon: Icons.home_repair_service_rounded,
      color: FloodaColors.hydroBlue,
    ),
    SafetyInstruction(
      title: 'Boil Water & Discard Flood-Touched Food',
      detail:
          'Boil or disinfect tap water until cleared safe. Throw away perishable food or medicines exposed to floodwater.',
      icon: Icons.water_drop_rounded,
      color: FloodaColors.watchAmber,
    ),
    SafetyInstruction(
      title: 'Document All Damage Before Cleanup',
      detail:
          'Take clear photos and videos of structural and property damage for insurance and disaster relief claims.',
      icon: Icons.photo_camera_rounded,
      color: FloodaColors.oceanDeep,
    ),
  ];

  static const List<EmergencyContact> emergencyContacts = [
    EmergencyContact(
      name: 'National Emergency Helpline',
      number: '112',
      role: 'Police, Fire & Immediate Disaster Rescue',
      icon: Icons.emergency_rounded,
      color: FloodaColors.criticalRed,
    ),
    EmergencyContact(
      name: 'Disaster & Flood Control Room',
      number: '1070',
      role: '24/7 State / District Flood Operations Center',
      icon: Icons.waves_rounded,
      color: FloodaColors.hydroBlue,
    ),
    EmergencyContact(
      name: 'Emergency Medical / Ambulance',
      number: '108',
      role: 'Urgent Medical Evacuation & Trauma Care',
      icon: Icons.medical_services_rounded,
      color: FloodaColors.safeEmerald,
    ),
    EmergencyContact(
      name: 'Fire & Swift-Water Rescue',
      number: '101',
      role: 'Trapped Vehicle & Structural Rescue',
      icon: Icons.local_fire_department_rounded,
      color: FloodaColors.warningOrange,
    ),
  ];

  static const List<CommunityPost> communityPosts = [
    CommunityPost(
      id: 1,
      authorName: 'Meera K.',
      zone: 'Zone B • East Riverbank',
      category: 'Road Update',
      title: 'East Bridge Underpass Closed — Use North Bypass',
      message:
          'Water is ~10 inches deep under East Bridge. Police barricades are up. Take North Bypass toward Central High School.',
      helpfulCount: 14,
      createdAt: '20m ago',
    ),
    CommunityPost(
      id: 2,
      authorName: 'Civic Volunteers',
      zone: 'Zone C • Central Market',
      category: 'Supplies',
      title: 'Free Sandbags & Clean Water Bottles Available',
      message:
          'Community volunteers are distributing filled sandbags and 5L drinking water jugs at Central Market Gate 2 until 7 PM.',
      helpfulCount: 22,
      createdAt: '45m ago',
    ),
    CommunityPost(
      id: 3,
      authorName: 'Dr. Arjun R.',
      zone: 'Zone D • North Ridge',
      category: 'Safety Tip',
      title: 'Check Seniors & Keep Power Banks Charged',
      message:
          'Please check on elderly neighbors before dusk and keep emergency flashlights and power banks topped up.',
      helpfulCount: 9,
      createdAt: '2h ago',
    ),
  ];

  static const List<SafetyArticle> safetyArticles = [
    SafetyArticle(
      id: 'art1',
      title: 'Turn Around, Don\'t Drown: Water Depth Hazards',
      summary:
          'Why 6 inches of moving water can knock you down and 12 inches can float a car.',
      content:
          'According to the National Weather Service (NWS), just 6 inches (15 cm) of fast-moving floodwater can knock an adult off their feet and stall most passenger vehicles. At 12 inches (30 cm), rushing water can float and carry away small cars; at 18–24 inches, it can sweep away SUVs and pickup trucks. Never drive around road barricades or through flooded underpasses, especially at night when roadbeds may be washed out.',
      category: 'During Flood',
      phase: 'During',
      readTimeMinutes: 3,
      source: 'National Weather Service (NWS)',
      tags: ['driving', 'water depth', 'barricades', 'safety'],
      icon: Icons.directions_car_filled_rounded,
      color: FloodaColors.criticalRed,
    ),
    SafetyArticle(
      id: 'art2',
      title: 'Building a 72-Hour Flood Emergency Go-Bag',
      summary:
          'Exact FEMA & Ready.gov quantities for water, food, documents, power, and first aid.',
      content:
          'Ready.gov recommends preparing to be self-sufficient for at least 72 hours (3 days). Pack at least 1 gallon (~3.8 liters) of drinking water per person per day, a 3-day supply of non-perishable food with a manual can opener, a battery or hand-crank weather radio, flashlight, power banks, 7-day prescription medications, first-aid supplies, small bills of cash, and copies of IDs and insurance policies in a waterproof container.',
      category: 'Preparedness',
      phase: 'Before',
      readTimeMinutes: 4,
      source: 'Ready.gov / FEMA',
      tags: ['kit', 'go-bag', 'water', 'food', 'documents'],
      icon: Icons.backpack_rounded,
      color: FloodaColors.hydroBlue,
    ),
    SafetyArticle(
      id: 'art3',
      title: 'Pre-Mapping Two Evacuation Routes to Higher Ground',
      summary:
          'How to plan alternate exits away from floodplains, bridges, and low-lying roads.',
      content:
          'Before a flood watch escalates, identify at least two evacuation routes from your home and workplace to higher ground. Avoid routes that cross low bridges, drainage canals, or coastal causeways. Share your family meeting point and out-of-area emergency contact so everyone knows where to regroup if cellular networks become congested.',
      category: 'Evacuation',
      phase: 'Before',
      readTimeMinutes: 3,
      source: 'Ready.gov / Red Cross',
      tags: ['routes', 'shelter', 'family plan', 'evacuation'],
      icon: Icons.alt_route_rounded,
      color: FloodaColors.oceanDeep,
    ),
    SafetyArticle(
      id: 'art4',
      title: 'Electrical & Gas Safety When Water Enters Your Home',
      summary:
          'Critical rules for shutting off utilities without risking electrocution.',
      content:
          'Never touch electrical panels, circuit breakers, or plugged-in appliances while standing in water or on a wet floor. If authorities advise shutting off utilities and the area around your main breaker or gas valve is completely dry, turn them off before evacuating. If water has already reached electrical outlets, leave immediately and wait for utility professionals to inspect the system.',
      category: 'During Flood',
      phase: 'During',
      readTimeMinutes: 3,
      source: 'Ready.gov / FEMA',
      tags: ['electricity', 'gas', 'breaker', 'home safety'],
      icon: Icons.electrical_services_rounded,
      color: FloodaColors.warningOrange,
    ),
    SafetyArticle(
      id: 'art5',
      title: 'Safe Drinking Water & Food After a Flood',
      summary:
          'How to disinfect tap water and identify contaminated food and medicine.',
      content:
          'Floodwaters often carry sewage, bacteria, and chemical runoff. Until local authorities issue an official safe-water notice, boil tap water vigorously for at least 1 minute (or use unscented household bleach per emergency guidelines) before drinking, brushing teeth, or cooking. Discard any perishable food, open containers, or medications that came into contact with floodwater.',
      category: 'Health & Water',
      phase: 'After',
      readTimeMinutes: 4,
      source: 'CDC / Red Cross',
      tags: ['water', 'boil', 'food', 'hygiene', 'contamination'],
      icon: Icons.water_drop_rounded,
      color: FloodaColors.watchAmber,
    ),
    SafetyArticle(
      id: 'art6',
      title: 'Post-Flood Cleanup, Mold Prevention & Claims',
      summary:
          '24–48 hour drying guidelines and documenting property damage safely.',
      content:
          'Return home only after officials declare the area safe. Before moving debris or cleaning, take clear photos and videos of all structural and personal property damage for insurance and disaster relief claims. Wear waterproof boots, gloves, and dust masks. Dry and disinfect wet surfaces within 24–48 hours to prevent mold growth, and have licensed technicians inspect HVAC, gas, and electrical systems.',
      category: 'Recovery',
      phase: 'After',
      readTimeMinutes: 5,
      source: 'Ready.gov / FEMA',
      tags: ['recovery', 'mold', 'insurance', 'cleanup'],
      icon: Icons.home_repair_service_rounded,
      color: FloodaColors.safeEmerald,
    ),
  ];

  static const List<QuizQuestion> floodQuiz = [
    QuizQuestion(
      question:
          'How many inches of fast-moving water can knock an adult off their feet?',
      options: ['2 inches', '6 inches', '18 inches', '36 inches'],
      correctIndex: 1,
      explanation:
          'NWS: Just 6 inches (15 cm) of moving water can knock an adult down.',
    ),
    QuizQuestion(
      question:
          'How much rushing water is enough to float and sweep away most passenger cars?',
      options: ['4 inches', '12 inches (1 ft)', '30 inches', '48 inches'],
      correctIndex: 1,
      explanation:
          'NWS Turn Around, Don\'t Drown®: 12 inches of rushing water can float most cars.',
    ),
    QuizQuestion(
      question:
          'How much drinking water per person per day does Ready.gov recommend storing?',
      options: [
        '0.25 gallon (1 L)',
        '1 gallon (~3.8 L)',
        '3 gallons (11 L)',
        '5 gallons (19 L)',
      ],
      correctIndex: 1,
      explanation:
          'Ready.gov recommends 1 gallon (~3.8 L) per person per day for at least 3 days.',
    ),
    QuizQuestion(
      question:
          'Within how many hours should wet indoor areas be dried to prevent mold after a flood?',
      options: ['24–48 hours', '5–7 days', '10 days', '2 weeks'],
      correctIndex: 0,
      explanation:
          'FEMA/CDC advise drying and disinfecting wet surfaces within 24–48 hours.',
    ),
  ];
}
