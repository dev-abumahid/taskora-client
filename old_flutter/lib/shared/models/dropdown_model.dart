class DropdownModel {
  final String label;
  final String value;
  final int? unit;

  DropdownModel({required this.label, required this.value, this.unit});

  final durations = <DropdownModel>[
    DropdownModel(label: 'Single Task', value: 'single_task', unit: 0),
    DropdownModel(label: '1 Month', value: '1_month', unit: 1),
    DropdownModel(label: '3 Month', value: '3_month', unit: 3),
    DropdownModel(label: '6 Month', value: '6_month', unit: 6),
  ];

  final paymentFrequency = <DropdownModel>[
    DropdownModel(label: 'Weekly', value: 'weekly'),
    DropdownModel(label: 'Fortnightly', value: 'fortnightly'),
    DropdownModel(label: 'Monthly', value: 'monthly'),
  ];

  final workFrequency = <DropdownModel>[
    DropdownModel(label: 'Daily', value: 'daily'),
    DropdownModel(label: 'Custom', value: 'custom'),
  ];

  final timeFrequency = <DropdownModel>[
    DropdownModel(label: 'Flexible', value: 'flexible'),
    DropdownModel(label: 'Time Slot', value: 'time_slot'),
  ];

  final days = <DropdownModel>[
    DropdownModel(label: 'Monday', value: 'monday'),
    DropdownModel(label: 'Tuesday', value: 'tuesday'),
    DropdownModel(label: 'Wednesday', value: 'wednesday'),
    DropdownModel(label: 'Thursday', value: 'thursday'),
    DropdownModel(label: 'Friday', value: 'friday'),
    DropdownModel(label: 'Saturday', value: 'saturday'),
    DropdownModel(label: 'Sunday', value: 'sunday'),
  ];

  final countries = <DropdownModel>[DropdownModel(label: 'AU', value: 'au')];

  static final refundReasons = <DropdownModel>[
    DropdownModel(label: 'Poor service quality', value: 'poor_service_quality'),
    DropdownModel(
      label: 'Service not as described',
      value: 'wrong_service_provided',
    ),
    DropdownModel(label: 'Work incomplete', value: 'service_not_completed'),
    DropdownModel(label: 'Provider no show', value: 'provider_no_show'),
    DropdownModel(label: 'Safety concern', value: 'safety_concern'),
    DropdownModel(label: 'Other', value: 'other'),
  ];
}
