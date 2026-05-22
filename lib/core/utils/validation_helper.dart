class ValidationHelper {
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    
    final email = value.trim();
    
    // Robust email regex
    final emailRegex = RegExp(
      r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$",
    );
    
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    // Typo detection for common domains
    final typoMatch = _detectEmailTypo(email);
    if (typoMatch != null) {
      return 'Did you mean "$typoMatch"? Please check for typos.';
    }

    return null;
  }

  static String? _detectEmailTypo(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return null;
    
    final domain = parts[1].toLowerCase();
    
    // Gmail typos
    const gmailTypos = [
      'gnail.com', 'gamil.com', 'gmial.com', 'gmaill.com', 
      'gmal.com', 'gmai.com', 'gimail.com', 'googlmail.com'
    ];
    if (gmailTypos.contains(domain)) return 'gmail.com';
    
    // Yahoo typos
    const yahooTypos = ['yaho.com', 'yahooo.com', 'yhoo.com'];
    if (yahooTypos.contains(domain)) return 'yahoo.com';
    
    // Outlook/Hotmail typos
    const outlookTypos = ['outlok.com', 'hotmal.com', 'hotmial.com'];
    if (outlookTypos.contains(domain)) return 'outlook.com';

    // iCloud typos
    const icloudTypos = ['iclod.com', 'icloude.com'];
    if (icloudTypos.contains(domain)) return 'icloud.com';

    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters long';
    }
    return null;
  }

  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your phone number';
    }
    if (value.length < 7) {
      return 'Please enter a valid phone number';
    }
    return null;
  }
}
