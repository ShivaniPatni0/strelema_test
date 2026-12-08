class Validators {
  static String? name(String? v) {
    if (v == null || v.trim().isEmpty) return 'Citizen name is required';
    if (v.trim().length < 3) return 'Name must be at least 3 characters';
    return null;
  }

  static String? mobile(String? v) {
    if (v == null || v.isEmpty) return 'Mobile number is required';
    if (!RegExp(r'^\d{10}$').hasMatch(v)) return 'Enter a valid 10-digit number';
    return null;
  }

  static String? required(String? v, String label) {
    if (v == null || v.isEmpty) return 'Please select $label';
    return null;
  }
}
