import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_language.dart';

export 'categories.dart';

/// Central translation table for every screen from the dashboard onward.
/// Auth/splash screens show both languages stacked instead of using this.
class S {
  S._();

  static const Map<String, Map<AppLanguage, String>> _table = {
    // Dashboard / shell
    'home': {AppLanguage.english: 'Home', AppLanguage.malayalam: 'ഹോം'},
    'find_worker_tab': {
      AppLanguage.english: 'Find Worker',
      AppLanguage.malayalam: 'തൊഴിലാളി',
    },
    'messages': {
      AppLanguage.english: 'Messages',
      AppLanguage.malayalam: 'സന്ദേശങ്ങൾ',
    },
    'profile': {
      AppLanguage.english: 'Profile',
      AppLanguage.malayalam: 'പ്രൊഫൈൽ',
    },
    'search_categories': {
      AppLanguage.english: 'Search services, e.g. Electrician',
      AppLanguage.malayalam: 'സേവനങ്ങൾ തിരയുക, ഉദാ. ഇലക്ട്രീഷ്യൻ',
    },
    'enter_city': {
      AppLanguage.english: 'City, e.g. Kochi',
      AppLanguage.malayalam: 'നഗരം, ഉദാ. കൊച്ചി',
    },
    'search': {AppLanguage.english: 'Search', AppLanguage.malayalam: 'തിരയുക'},
    'all_services': {
      AppLanguage.english: 'All Services',
      AppLanguage.malayalam: 'എല്ലാ സേവനങ്ങളും',
    },
    'worker_word': {
      AppLanguage.english: 'worker',
      AppLanguage.malayalam: 'തൊഴിലാളി',
    },
    'workers_word': {
      AppLanguage.english: 'workers',
      AppLanguage.malayalam: 'തൊഴിലാളികൾ',
    },
    'view_all_workers': {
      AppLanguage.english: 'View all workers',
      AppLanguage.malayalam: 'എല്ലാ തൊഴിലാളികളെയും കാണുക',
    },
    'no_services_match': {
      AppLanguage.english: 'No matching service found',
      AppLanguage.malayalam: 'യോജിക്കുന്ന സേവനം കണ്ടെത്തിയില്ല',
    },
    'choose_service': {
      AppLanguage.english: 'Choose a service',
      AppLanguage.malayalam: 'ഒരു സേവനം തിരഞ്ഞെടുക്കുക',
    },
    'close': {AppLanguage.english: 'Close', AppLanguage.malayalam: 'അടയ്ക്കുക'},
    'greeting': {
      AppLanguage.english: 'Welcome back',
      AppLanguage.malayalam: 'തിരികെ സ്വാഗതം',
    },
    'find_worker_title': {
      AppLanguage.english: 'Find Worker',
      AppLanguage.malayalam: 'തൊഴിലാളിയെ കണ്ടെത്തുക',
    },
    'find_worker_desc': {
      AppLanguage.english: 'Search skilled workers near your location',
      AppLanguage.malayalam:
          'നിങ്ങളുടെ സ്ഥലത്തിന് സമീപമുള്ള തൊഴിലാളികളെ തിരയുക',
    },

    // Find Work form
    'add_your_details': {
      AppLanguage.english: 'Add Your Work Details',
      AppLanguage.malayalam: 'നിങ്ങളുടെ ജോലി വിവരങ്ങൾ ചേർക്കുക',
    },
    'profile_photo': {
      AppLanguage.english: 'Profile Photo',
      AppLanguage.malayalam: 'പ്രൊഫൈൽ ഫോട്ടോ',
    },
    'tap_to_upload': {
      AppLanguage.english: 'Tap to upload',
      AppLanguage.malayalam: 'അപ്‌ലോഡ് ചെയ്യാൻ ടാപ്പ് ചെയ്യുക',
    },
    'full_name': {
      AppLanguage.english: 'Full Name',
      AppLanguage.malayalam: 'മുഴുവൻ പേര്',
    },
    'work_category': {
      AppLanguage.english: 'What kind of work do you do?',
      AppLanguage.malayalam: 'നിങ്ങൾ ഏത് തരം ജോലിയാണ് ചെയ്യുന്നത്?',
    },
    'experience_years': {
      AppLanguage.english: 'Years of Experience',
      AppLanguage.malayalam: 'പരിചയമുള്ള വർഷങ്ങൾ',
    },
    'about_you': {
      AppLanguage.english: 'About You (optional)',
      AppLanguage.malayalam: 'നിങ്ങളെക്കുറിച്ച് (ഓപ്ഷണൽ)',
    },
    'about_hint': {
      AppLanguage.english: 'Tell customers about your work…',
      AppLanguage.malayalam:
          'നിങ്ങളുടെ ജോലിയെക്കുറിച്ച് ഉപഭോക്താക്കളോട് പറയുക…',
    },
    'work_photos': {
      AppLanguage.english: 'Photos of Your Work (2–3)',
      AppLanguage.malayalam: 'നിങ്ങളുടെ ജോലിയുടെ ഫോട്ടോകൾ (2–3)',
    },
    'add_photo': {
      AppLanguage.english: 'Add Photo',
      AppLanguage.malayalam: 'ഫോട്ടോ ചേർക്കുക',
    },
    'city': {AppLanguage.english: 'City', AppLanguage.malayalam: 'നഗരം'},
    'country': {
      AppLanguage.english: 'Country',
      AppLanguage.malayalam: 'രാജ്യം',
    },
    'phone_optional': {
      AppLanguage.english: 'Contact Number',
      AppLanguage.malayalam: 'ബന്ധപ്പെടേണ്ട നമ്പർ',
    },
    'submit_listing': {
      AppLanguage.english: 'Submit My Listing',
      AppLanguage.malayalam: 'എന്റെ ലിസ്റ്റിംഗ് സമർപ്പിക്കുക',
    },
    'listing_success': {
      AppLanguage.english: 'Your profile is now live for customers to find!',
      AppLanguage.malayalam:
          'നിങ്ങളുടെ പ്രൊഫൈൽ ഇപ്പോൾ ഉപഭോക്താക്കൾക്ക് കണ്ടെത്താൻ ലഭ്യമാണ്!',
    },
    'required_field': {
      AppLanguage.english: 'This field is required',
      AppLanguage.malayalam: 'ഈ ഫീൽഡ് നിർബന്ധമാണ്',
    },

    // Find Worker search
    'search_hint': {
      AppLanguage.english: 'Search e.g. Plumber, Electrician…',
      AppLanguage.malayalam: 'തിരയുക ഉദാ. പ്ലംബർ, ഇലക്ട്രീഷ്യൻ…',
    },
    'select_category': {
      AppLanguage.english: 'Select Category',
      AppLanguage.malayalam: 'വിഭാഗം തിരഞ്ഞെടുക്കുക',
    },
    'all': {AppLanguage.english: 'All', AppLanguage.malayalam: 'എല്ലാം'},
    'location': {
      AppLanguage.english: 'Location',
      AppLanguage.malayalam: 'സ്ഥലം',
    },
    'filter_by_location': {
      AppLanguage.english: 'Filter by city or country',
      AppLanguage.malayalam:
          'നഗരം അല്ലെങ്കിൽ രാജ്യം അനുസരിച്ച് ഫിൽട്ടർ ചെയ്യുക',
    },
    'workers_found': {
      AppLanguage.english: 'workers found',
      AppLanguage.malayalam: 'തൊഴിലാളികളെ കണ്ടെത്തി',
    },
    'no_workers_found': {
      AppLanguage.english: 'No workers found',
      AppLanguage.malayalam: 'തൊഴിലാളികളെ കണ്ടെത്തിയില്ല',
    },
    'try_different_search': {
      AppLanguage.english: 'Try a different category or location',
      AppLanguage.malayalam: 'മറ്റൊരു വിഭാഗം അല്ലെങ്കിൽ സ്ഥലം പരീക്ഷിക്കുക',
    },
    'clear_filters': {
      AppLanguage.english: 'Clear Filters',
      AppLanguage.malayalam: 'ഫിൽട്ടറുകൾ മായ്ക്കുക',
    },

    // Worker detail
    'view_profile': {
      AppLanguage.english: 'View Profile',
      AppLanguage.malayalam: 'പ്രൊഫൈൽ കാണുക',
    },
    'call_now': {
      AppLanguage.english: 'Call Now',
      AppLanguage.malayalam: 'ഇപ്പോൾ വിളിക്കുക',
    },
    'send_message': {
      AppLanguage.english: 'Send Message',
      AppLanguage.malayalam: 'സന്ദേശം അയയ്ക്കുക',
    },
    'about': {AppLanguage.english: 'About', AppLanguage.malayalam: 'വിവരണം'},
    'work_gallery': {
      AppLanguage.english: 'Work Gallery',
      AppLanguage.malayalam: 'ജോലി ഗാലറി',
    },
    'years_exp': {
      AppLanguage.english: 'yrs experience',
      AppLanguage.malayalam: 'വർഷത്തെ പരിചയം',
    },

    // Profile tab
    'my_profile': {
      AppLanguage.english: 'My Profile',
      AppLanguage.malayalam: 'എന്റെ പ്രൊഫൈൽ',
    },
    'my_listing': {
      AppLanguage.english: 'My Work Listing',
      AppLanguage.malayalam: 'എന്റെ ജോലി ലിസ്റ്റിംഗ്',
    },
    'settings': {
      AppLanguage.english: 'Settings',
      AppLanguage.malayalam: 'ക്രമീകരണങ്ങൾ',
    },
    'language': {AppLanguage.english: 'Language', AppLanguage.malayalam: 'ഭാഷ'},
    'logout': {
      AppLanguage.english: 'Log Out',
      AppLanguage.malayalam: 'ലോഗ് ഔട്ട്',
    },
    'no_listing_yet': {
      AppLanguage.english: "You haven't listed your work yet",
      AppLanguage.malayalam:
          'നിങ്ങൾ ഇതുവരെ നിങ്ങളുടെ ജോലി ലിസ്റ്റ് ചെയ്തിട്ടില്ല',
    },
    'create_listing': {
      AppLanguage.english: 'Create Worker Profile',
      AppLanguage.malayalam: 'തൊഴിലാളി പ്രൊഫൈൽ സൃഷ്ടിക്കുക',
    },
    'coming_soon': {
      AppLanguage.english: 'Coming soon',
      AppLanguage.malayalam: 'ഉടൻ വരുന്നു',
    },
    'attach_document': {
      AppLanguage.english: 'Send a document',
      AppLanguage.malayalam: 'ഡോക്യുമെന്റ് അയയ്ക്കുക',
    },
    'hold_to_record': {
      AppLanguage.english: 'Hold to record, release to send',
      AppLanguage.malayalam:
          'റെക്കോർഡ് ചെയ്യാൻ അമർത്തിപ്പിടിക്കുക, അയയ്ക്കാൻ വിടുക',
    },
    'slide_to_cancel': {
      AppLanguage.english: 'Slide to cancel',
      AppLanguage.malayalam: 'റദ്ദാക്കാൻ സ്ലൈഡ് ചെയ്യുക',
    },
    'mic_denied': {
      AppLanguage.english: 'Microphone access is off. Turn it on in Settings.',
      AppLanguage.malayalam:
          'മൈക്രോഫോൺ ആക്‌സസ് ഓഫ് ആണ്. സെറ്റിംഗ്സിൽ ഓൺ ചെയ്യുക.',
    },
    'record_failed': {
      AppLanguage.english: 'Recording failed. Try again.',
      AppLanguage.malayalam: 'റെക്കോർഡിംഗ് പരാജയപ്പെട്ടു. വീണ്ടും ശ്രമിക്കുക.',
    },
    'file_too_large': {
      AppLanguage.english: 'File is too large. The limit is 16 MB.',
      AppLanguage.malayalam: 'ഫയൽ വളരെ വലുതാണ്. പരിധി 16 MB.',
    },
    'file_type_not_allowed': {
      AppLanguage.english: 'This file type cannot be shared.',
      AppLanguage.malayalam: 'ഈ തരം ഫയൽ പങ്കിടാൻ കഴിയില്ല.',
    },
    'file_no_app': {
      AppLanguage.english: 'No app on this phone can open this file.',
      AppLanguage.malayalam: 'ഈ ഫയൽ തുറക്കാൻ ഫോണിൽ ആപ്പ് ഇല്ല.',
    },
    'file_open_failed': {
      AppLanguage.english: 'Could not open the file. Try again.',
      AppLanguage.malayalam: 'ഫയൽ തുറക്കാനായില്ല. വീണ്ടും ശ്രമിക്കുക.',
    },
    'type_a_message': {
      AppLanguage.english: 'Type a message…',
      AppLanguage.malayalam: 'ഒരു സന്ദേശം ടൈപ്പ് ചെയ്യുക…',
    },
    'log_in': {
      AppLanguage.english: 'Log In',
      AppLanguage.malayalam: 'പ്രവേശിക്കുക',
    },
    'welcome_back_login': {
      AppLanguage.english: 'Welcome back! Log in to continue.',
      AppLanguage.malayalam: 'സ്വാഗതം! തുടരാൻ പ്രവേശിക്കുക.',
    },
    'email_address': {
      AppLanguage.english: 'Email',
      AppLanguage.malayalam: 'ഇമെയിൽ',
    },
    'email_hint': {
      AppLanguage.english: 'you@example.com',
      AppLanguage.malayalam: 'you@example.com',
    },
    'phone_hint': {
      AppLanguage.english: '10-digit mobile number',
      AppLanguage.malayalam: '10 അക്ക മൊബൈൽ നമ്പർ',
    },
    'password': {
      AppLanguage.english: 'Password',
      AppLanguage.malayalam: 'പാസ്‌വേഡ്',
    },
    'confirm_password': {
      AppLanguage.english: 'Confirm Password',
      AppLanguage.malayalam: 'പാസ്‌വേഡ് സ്ഥിരീകരിക്കുക',
    },
    'no_account': {
      AppLanguage.english: 'Don\'t have an account?',
      AppLanguage.malayalam: 'അക്കൗണ്ട് ഇല്ലേ?',
    },
    'sign_up': {
      AppLanguage.english: 'Sign Up',
      AppLanguage.malayalam: 'രജിസ്റ്റർ ചെയ്യുക',
    },
    'have_account': {
      AppLanguage.english: 'Already have an account?',
      AppLanguage.malayalam: 'ഇതിനകം അക്കൗണ്ട് ഉണ്ടോ?',
    },
    'create_account': {
      AppLanguage.english: 'Create Account',
      AppLanguage.malayalam: 'അക്കൗണ്ട് സൃഷ്ടിക്കുക',
    },
    'signup_subtitle': {
      AppLanguage.english: 'Join Sahayi to find work or trusted help nearby.',
      AppLanguage.malayalam:
          'ജോലി കണ്ടെത്താനോ വിശ്വസനീയമായ സഹായം കണ്ടെത്താനോ സഹായിയിൽ ചേരുക.',
    },
    'consent_terms': {
      AppLanguage.english:
          "This app is provided on an 'as is' basis without warranties of any kind. We are not liable for any losses resulting from your use of the app or any transactions conducted outside the official platform.",
      AppLanguage.malayalam:
          "ഈ ആപ്പ് യാതൊരു വിധ വാറന്റിയും ഇല്ലാതെ 'ഉള്ളതുപോലെ' എന്ന അടിസ്ഥാനത്തിലാണ് നൽകുന്നത്. ആപ്പിന്റെ ഉപയോഗത്തിൽ നിന്നോ ഔദ്യോഗിക പ്ലാറ്റ്‌ഫോമിന് പുറത്ത് നടത്തുന്ന ഇടപാടുകളിൽ നിന്നോ ഉണ്ടാകുന്ന നഷ്ടങ്ങൾക്ക് ഞങ്ങൾ ഉത്തരവാദികളല്ല.",
    },
    'consent_no_bypass': {
      AppLanguage.english:
          'Users and service providers are strictly prohibited from exchanging direct contact information to bypass the app. All communications and bookings must occur through the official platform. Bypassing the app violates our policy and will lead to immediate account suspension.',
      AppLanguage.malayalam:
          'ആപ്പ് ഒഴിവാക്കുന്നതിനായി ഉപയോക്താക്കളും സേവന ദാതാക്കളും നേരിട്ടുള്ള ബന്ധപ്പെടൽ വിവരങ്ങൾ കൈമാറുന്നത് കർശനമായി നിരോധിച്ചിരിക്കുന്നു. എല്ലാ ആശയവിനിമയങ്ങളും ബുക്കിംഗുകളും ഔദ്യോഗിക പ്ലാറ്റ്‌ഫോമിലൂടെ മാത്രമേ നടക്കാവൂ. ആപ്പ് ഒഴിവാക്കുന്നത് ഞങ്ങളുടെ നയത്തിന്റെ ലംഘനമാണ്, ഇത് ഉടനടി അക്കൗണ്ട് സസ്പെൻഷനിലേക്ക് നയിക്കും.',
    },
    'err_consent': {
      AppLanguage.english: 'Please tick to agree before continuing',
      AppLanguage.malayalam: 'തുടരുന്നതിന് മുമ്പ് ടിക്ക് ചെയ്ത് സമ്മതിക്കുക',
    },
    'name_hint': {
      AppLanguage.english: 'e.g. Anjali Nair',
      AppLanguage.malayalam: 'ഉദാ: അഞ്ജലി നായർ',
    },
    'err_name': {
      AppLanguage.english: 'Please enter your name',
      AppLanguage.malayalam: 'നിങ്ങളുടെ പേര് നൽകുക',
    },
    'err_email': {
      AppLanguage.english: 'Enter a valid email address',
      AppLanguage.malayalam: 'സാധുവായ ഇമെയിൽ വിലാസം നൽകുക',
    },
    'err_phone': {
      AppLanguage.english: 'Enter a valid 10-digit number',
      AppLanguage.malayalam: 'സാധുവായ 10 അക്ക നമ്പർ നൽകുക',
    },
    'err_password': {
      AppLanguage.english: 'Password must be at least 6 characters',
      AppLanguage.malayalam: 'പാസ്‌വേഡ് കുറഞ്ഞത് 6 അക്ഷരം വേണം',
    },
    'err_match': {
      AppLanguage.english: 'Passwords don\'t match',
      AppLanguage.malayalam: 'പാസ്‌വേഡുകൾ പൊരുത്തപ്പെടുന്നില്ല',
    },
    'tagline': {
      AppLanguage.english: 'Reliable service, now at your home too.',
      AppLanguage.malayalam: 'വിശ്വസനീയ സേവനം, ഇനി നിങ്ങളുടെ വീട്ടിലും.',
    },
    'access_title': {
      AppLanguage.english: 'Activate Sahayi',
      AppLanguage.malayalam: 'സഹായി സജീവമാക്കുക',
    },
    'access_subtitle': {
      AppLanguage.english:
          'Pay once to use the app: worker listing, contacts and messages are all unlocked.',
      AppLanguage.malayalam:
          'ആപ്പ് ഉപയോഗിക്കാൻ ഒരിക്കൽ മാത്രം പണമടയ്ക്കുക: തൊഴിലാളി ലിസ്റ്റിംഗ്, കോൺടാക്റ്റുകൾ, സന്ദേശങ്ങൾ എല്ലാം അൺലോക്ക് ആകും.',
    },
    'access_fee': {
      AppLanguage.english: 'Sahayi Access Fee',
      AppLanguage.malayalam: 'സഹായി ആക്സസ് ഫീസ്',
    },
    'perk_listing': {
      AppLanguage.english: 'Worker listing: publish your own profile',
      AppLanguage.malayalam:
          'തൊഴിലാളി ലിസ്റ്റിംഗ്: നിങ്ങളുടെ പ്രൊഫൈൽ പ്രസിദ്ധീകരിക്കാം',
    },
    'perk_contacts': {
      AppLanguage.english: 'Unlock contacts: call any worker',
      AppLanguage.malayalam:
          'കോൺടാക്റ്റുകൾ അൺലോക്ക്: ഏത് തൊഴിലാളിയെയും വിളിക്കാം',
    },
    'perk_message': {
      AppLanguage.english: 'Message any worker',
      AppLanguage.malayalam: 'ഏത് തൊഴിലാളിക്കും സന്ദേശം അയയ്ക്കാം',
    },
    'available': {
      AppLanguage.english: 'Available',
      AppLanguage.malayalam: 'ലഭ്യമാണ്',
    },
    'booked': {
      AppLanguage.english: 'Booked',
      AppLanguage.malayalam: 'ബുക്ക് ചെയ്തു',
    },
    'availability': {
      AppLanguage.english: 'Availability',
      AppLanguage.malayalam: 'ലഭ്യത',
    },
    'now_available': {
      AppLanguage.english: 'Customers now see you as Available',
      AppLanguage.malayalam:
          'ഉപഭോക്താക്കൾ ഇപ്പോൾ നിങ്ങളെ "ലഭ്യമാണ്" എന്ന് കാണും',
    },
    'now_booked': {
      AppLanguage.english: 'Customers now see you as Booked',
      AppLanguage.malayalam:
          'ഉപഭോക്താക്കൾ ഇപ്പോൾ നിങ്ങളെ "ബുക്ക് ചെയ്തു" എന്ന് കാണും',
    },
    'availability_hint': {
      AppLanguage.english:
          'Turn off when you are booked. Customers will see "Booked".',
      AppLanguage.malayalam:
          'ബുക്ക് ആയിരിക്കുമ്പോൾ ഓഫ് ചെയ്യുക. ഉപഭോക്താക്കൾ "ബുക്ക് ചെയ്തു" എന്ന് കാണും.',
    },
    'incl_taxes': {
      AppLanguage.english: '(Inclusive of all Taxes)',
      AppLanguage.malayalam: '(എല്ലാ നികുതികളും ഉൾപ്പെടെ)',
    },
    'one_time': {
      AppLanguage.english: 'One-time charge, no renewals',
      AppLanguage.malayalam: 'ഒറ്റത്തവണ ചാർജ്, പുതുക്കൽ ഇല്ല',
    },
    'pay_now': {
      AppLanguage.english: 'Pay Now',
      AppLanguage.malayalam: 'ഇപ്പോൾ അടയ്ക്കുക',
    },
    'payment_success': {
      AppLanguage.english: 'Payment Successful',
      AppLanguage.malayalam: 'പേയ്‌മെന്റ് വിജയകരം',
    },
    'verified': {
      AppLanguage.english: 'Verified',
      AppLanguage.malayalam: 'സ്ഥിരീകരിച്ചു',
    },
    'rating_label': {
      AppLanguage.english: 'Rating',
      AppLanguage.malayalam: 'റേറ്റിംഗ്',
    },
    'experience_label': {
      AppLanguage.english: 'Experience',
      AppLanguage.malayalam: 'പരിചയം',
    },
    'years_short': {
      AppLanguage.english: 'Years',
      AppLanguage.malayalam: 'വർഷം',
    },
    'err_invalid_login': {
      AppLanguage.english: 'Wrong email or password',
      AppLanguage.malayalam: 'ഇമെയിലോ പാസ്‌വേഡോ തെറ്റാണ്',
    },
    'err_phone_taken': {
      AppLanguage.english: 'This email is already registered. Please log in.',
      AppLanguage.malayalam:
          'ഈ ഇമെയിൽ ഇതിനകം രജിസ്റ്റർ ചെയ്തിട്ടുണ്ട്. ദയവായി പ്രവേശിക്കുക.',
    },
    'err_network': {
      AppLanguage.english: 'No internet connection. Please try again.',
      AppLanguage.malayalam: 'ഇന്റർനെറ്റ് ഇല്ല. വീണ്ടും ശ്രമിക്കുക.',
    },
    'err_rate_limit': {
      AppLanguage.english: 'Too many attempts. Please wait a minute.',
      AppLanguage.malayalam: 'ഒരുപാട് ശ്രമങ്ങൾ. ഒരു മിനിറ്റ് കാത്തിരിക്കുക.',
    },
    'err_email_send': {
      AppLanguage.english:
          'Could not send the email. Please try again in a few minutes.',
      AppLanguage.malayalam:
          'ഇമെയിൽ അയയ്ക്കാനായില്ല. കുറച്ച് മിനിറ്റിനു ശേഷം വീണ്ടും ശ്രമിക്കുക.',
    },
    'err_payment': {
      AppLanguage.english:
          'Payment could not be completed. If money was deducted, it will unlock shortly.',
      AppLanguage.malayalam:
          'പേയ്‌മെന്റ് പൂർത്തിയായില്ല. പണം പോയെങ്കിൽ ഉടൻ അൺലോക്ക് ആകും.',
    },
    'err_generic': {
      AppLanguage.english: 'Something went wrong. Please try again.',
      AppLanguage.malayalam: 'എന്തോ പിഴവ് സംഭവിച്ചു. വീണ്ടും ശ്രമിക്കുക.',
    },
    'err_setup_confirm': {
      AppLanguage.english:
          'Server setup: turn OFF "Confirm email" in Supabase Auth settings.',
      AppLanguage.malayalam:
          'സെർവർ സെറ്റപ്പ്: Supabase Auth-ൽ "Confirm email" ഓഫ് ചെയ്യുക.',
    },
    'retry': {
      AppLanguage.english: 'Retry',
      AppLanguage.malayalam: 'വീണ്ടും ശ്രമിക്കുക',
    },
    'no_phone': {
      AppLanguage.english:
          'This worker has not shared a phone number. Send a message instead.',
      AppLanguage.malayalam:
          'ഈ തൊഴിലാളി ഫോൺ നമ്പർ നൽകിയിട്ടില്ല. സന്ദേശം അയയ്ക്കുക.',
    },
    'cant_message_self': {
      AppLanguage.english: 'This is your own listing.',
      AppLanguage.malayalam: 'ഇത് നിങ്ങളുടെ സ്വന്തം ലിസ്റ്റിംഗ് ആണ്.',
    },
    'cant_open_dialer': {
      AppLanguage.english: 'Could not open the phone dialer.',
      AppLanguage.malayalam: 'ഫോൺ ഡയലർ തുറക്കാനായില്ല.',
    },
    'photo_denied': {
      AppLanguage.english:
          'Photo access is off. Enable it in Settings to add photos.',
      AppLanguage.malayalam:
          'ഫോട്ടോ ആക്‌സസ് ഓഫ് ആണ്. ഫോട്ടോ ചേർക്കാൻ സെറ്റിംഗ്സിൽ ഓൺ ചെയ്യുക.',
    },
    'send_failed': {
      AppLanguage.english: 'Message not sent. Try again.',
      AppLanguage.malayalam: 'സന്ദേശം അയച്ചില്ല. വീണ്ടും ശ്രമിക്കുക.',
    },
    'new_label': {AppLanguage.english: 'New', AppLanguage.malayalam: 'പുതിയത്'},
    'update_listing': {
      AppLanguage.english: 'Update Listing',
      AppLanguage.malayalam: 'ലിസ്റ്റിംഗ് പുതുക്കുക',
    },
    'edit_listing': {
      AppLanguage.english: 'Edit Listing',
      AppLanguage.malayalam: 'ലിസ്റ്റിംഗ് എഡിറ്റ് ചെയ്യുക',
    },
    'listing_updated': {
      AppLanguage.english: 'Your listing was updated!',
      AppLanguage.malayalam: 'നിങ്ങളുടെ ലിസ്റ്റിംഗ് പുതുക്കി!',
    },
    'no_conversations': {
      AppLanguage.english: 'No conversations yet',
      AppLanguage.malayalam: 'ഇതുവരെ സംഭാഷണങ്ങൾ ഇല്ല',
    },
    'no_conversations_hint': {
      AppLanguage.english: 'Message a worker to start chatting.',
      AppLanguage.malayalam:
          'ചാറ്റ് തുടങ്ങാൻ ഒരു തൊഴിലാളിക്ക് സന്ദേശം അയയ്ക്കുക.',
    },
    'no_workers_yet': {
      AppLanguage.english: 'No workers listed yet. Be the first!',
      AppLanguage.malayalam:
          'ഇതുവരെ തൊഴിലാളികളെ ലിസ്റ്റ് ചെയ്തിട്ടില്ല. ആദ്യത്തെയാളാകൂ!',
    },
    'sahayi_member': {
      AppLanguage.english: 'Sahayi member',
      AppLanguage.malayalam: 'സഹായി അംഗം',
    },
    'sign_in_required': {
      AppLanguage.english: 'Please log in again.',
      AppLanguage.malayalam: 'ദയവായി വീണ്ടും പ്രവേശിക്കുക.',
    },
    'your_service': {
      AppLanguage.english: 'Your service',
      AppLanguage.malayalam: 'നിങ്ങളുടെ സേവനം',
    },
    'your_service_hint': {
      AppLanguage.english: 'e.g. Wall painting artist',
      AppLanguage.malayalam: 'ഉദാ: വാൾ പെയിന്റിംഗ് ആർട്ടിസ്റ്റ്',
    },
    'contact_options': {
      AppLanguage.english: 'Contact options',
      AppLanguage.malayalam: 'ബന്ധപ്പെടാനുള്ള ഓപ്ഷനുകൾ',
    },
    'contact_options_hint': {
      AppLanguage.english:
          'Customers only see the Call and Message buttons you turn on.',
      AppLanguage.malayalam:
          'നിങ്ങൾ ഓൺ ചെയ്ത കോൾ, സന്ദേശ ബട്ടണുകൾ മാത്രമേ ഉപഭോക്താക്കൾ കാണൂ.',
    },
    'who_can_see_number': {
      AppLanguage.english: 'Who can see my number',
      AppLanguage.malayalam: 'എന്റെ നമ്പർ ആർക്കൊക്കെ കാണാം',
    },
    'only_me': {
      AppLanguage.english: 'Only me',
      AppLanguage.malayalam: 'ഞാൻ മാത്രം',
    },
    'public_label': {
      AppLanguage.english: 'Public',
      AppLanguage.malayalam: 'എല്ലാവർക്കും',
    },
    'get_messages': {
      AppLanguage.english: 'Get messages',
      AppLanguage.malayalam: 'സന്ദേശങ്ങൾ സ്വീകരിക്കുക',
    },
    'enable_label': {
      AppLanguage.english: 'Enable',
      AppLanguage.malayalam: 'ഓൺ',
    },
    'disable_label': {
      AppLanguage.english: 'Disable',
      AppLanguage.malayalam: 'ഓഫ്',
    },
    'phone_now_public': {
      AppLanguage.english: 'Customers can now call you',
      AppLanguage.malayalam: 'ഉപഭോക്താക്കൾക്ക് ഇപ്പോൾ നിങ്ങളെ വിളിക്കാം',
    },
    'phone_now_private': {
      AppLanguage.english: 'Your number is now hidden. Only you can see it.',
      AppLanguage.malayalam:
          'നിങ്ങളുടെ നമ്പർ മറച്ചു. നിങ്ങൾക്ക് മാത്രമേ കാണാനാകൂ.',
    },
    'messages_now_on': {
      AppLanguage.english: 'Customers can now message you',
      AppLanguage.malayalam:
          'ഉപഭോക്താക്കൾക്ക് ഇപ്പോൾ നിങ്ങൾക്ക് സന്ദേശം അയയ്ക്കാം',
    },
    'messages_now_off': {
      AppLanguage.english: 'Messages are turned off for your profile',
      AppLanguage.malayalam: 'നിങ്ങളുടെ പ്രൊഫൈലിൽ സന്ദേശങ്ങൾ ഓഫ് ചെയ്തു',
    },
    'not_taking_contact': {
      AppLanguage.english:
          'This worker is not taking calls or messages right now.',
      AppLanguage.malayalam:
          'ഈ തൊഴിലാളി ഇപ്പോൾ കോളുകളോ സന്ദേശങ്ങളോ സ്വീകരിക്കുന്നില്ല.',
    },
    'call_worker': {
      AppLanguage.english: 'Call',
      AppLanguage.malayalam: 'വിളിക്കുക',
    },
    'messages_disabled': {
      AppLanguage.english: 'This worker has turned off messages.',
      AppLanguage.malayalam: 'ഈ തൊഴിലാളി സന്ദേശങ്ങൾ ഓഫ് ചെയ്തിരിക്കുന്നു.',
    },
    'err_android_only': {
      AppLanguage.english: 'Purchases are available on Android only.',
      AppLanguage.malayalam: 'പർച്ചേസുകൾ ആൻഡ്രോയിഡിൽ മാത്രമേ ലഭ്യമുള്ളൂ.',
    },
    'err_billing_unavailable': {
      AppLanguage.english:
          'Google Play is not available. Update Google Play and try again.',
      AppLanguage.malayalam:
          'ഗൂഗിൾ പ്ലേ ലഭ്യമല്ല. ഗൂഗിൾ പ്ലേ അപ്ഡേറ്റ് ചെയ്ത് വീണ്ടും ശ്രമിക്കുക.',
    },
    'err_product_not_found': {
      AppLanguage.english:
          'This purchase is not available right now. Please try later.',
      AppLanguage.malayalam: 'ഈ പർച്ചേസ് ഇപ്പോൾ ലഭ്യമല്ല. പിന്നീട് ശ്രമിക്കുക.',
    },
    'err_purchase_used': {
      AppLanguage.english:
          'This purchase was already used for another account.',
      AppLanguage.malayalam:
          'ഈ പർച്ചേസ് മറ്റൊരു അക്കൗണ്ടിനായി ഇതിനകം ഉപയോഗിച്ചു.',
    },
    'payment_pending': {
      AppLanguage.english:
          'Your payment is pending. You will be unlocked once Google Play confirms it.',
      AppLanguage.malayalam:
          'നിങ്ങളുടെ പേയ്‌മെന്റ് തീർപ്പാക്കാനുണ്ട്. ഗൂഗിൾ പ്ലേ സ്ഥിരീകരിച്ചാൽ അൺലോക്ക് ആകും.',
    },
    'forgot_password': {
      AppLanguage.english: 'Forgot password?',
      AppLanguage.malayalam: 'പാസ്‌വേഡ് മറന്നോ?',
    },
    'forgot_title': {
      AppLanguage.english: 'Forgot password',
      AppLanguage.malayalam: 'പാസ്‌വേഡ് മറന്നു',
    },
    'forgot_subtitle': {
      AppLanguage.english:
          'Enter your registered email. We will send you a verification code.',
      AppLanguage.malayalam:
          'രജിസ്റ്റർ ചെയ്ത ഇമെയിൽ നൽകുക. ഞങ്ങൾ ഒരു വെരിഫിക്കേഷൻ കോഡ് അയയ്ക്കും.',
    },
    'send_code': {
      AppLanguage.english: 'Send Code',
      AppLanguage.malayalam: 'കോഡ് അയയ്ക്കുക',
    },
    'verify_title': {
      AppLanguage.english: 'Verify code',
      AppLanguage.malayalam: 'കോഡ് സ്ഥിരീകരിക്കുക',
    },
    'otp_subtitle': {
      AppLanguage.english: 'Enter the code we sent to',
      AppLanguage.malayalam: 'ഞങ്ങൾ അയച്ച കോഡ് നൽകുക:',
    },
    'otp_label': {
      AppLanguage.english: 'Verification code',
      AppLanguage.malayalam: 'വെരിഫിക്കേഷൻ കോഡ്',
    },
    'verify_btn': {
      AppLanguage.english: 'Verify',
      AppLanguage.malayalam: 'സ്ഥിരീകരിക്കുക',
    },
    'resend_code': {
      AppLanguage.english: 'Resend code',
      AppLanguage.malayalam: 'കോഡ് വീണ്ടും അയയ്ക്കുക',
    },
    'resend_in': {
      AppLanguage.english: 'Resend code in',
      AppLanguage.malayalam: 'കോഡ് വീണ്ടും അയയ്ക്കാൻ',
    },
    'code_sent': {
      AppLanguage.english: 'A code was sent to your email',
      AppLanguage.malayalam: 'നിങ്ങളുടെ ഇമെയിലിലേക്ക് കോഡ് അയച്ചു',
    },
    'otp_spam_hint': {
      AppLanguage.english: 'Did not get it? Check your spam folder.',
      AppLanguage.malayalam: 'കിട്ടിയില്ലേ? സ്പാം ഫോൾഡർ പരിശോധിക്കുക.',
    },
    'err_otp': {
      AppLanguage.english: 'Enter the code from your email',
      AppLanguage.malayalam: 'ഇമെയിലിൽ ലഭിച്ച കോഡ് നൽകുക',
    },
    'err_otp_invalid': {
      AppLanguage.english: 'Invalid or expired code. Try again.',
      AppLanguage.malayalam:
          'കോഡ് തെറ്റാണ് അല്ലെങ്കിൽ കാലാവധി കഴിഞ്ഞു. വീണ്ടും ശ്രമിക്കുക.',
    },
    'err_same_password': {
      AppLanguage.english: 'New password must be different from the old one.',
      AppLanguage.malayalam:
          'പുതിയ പാസ്‌വേഡ് പഴയതിൽ നിന്ന് വ്യത്യസ്തമായിരിക്കണം.',
    },
    'reset_title': {
      AppLanguage.english: 'Set new password',
      AppLanguage.malayalam: 'പുതിയ പാസ്‌വേഡ് സജ്ജമാക്കുക',
    },
    'reset_subtitle': {
      AppLanguage.english: 'Choose a password you have not used before.',
      AppLanguage.malayalam:
          'മുമ്പ് ഉപയോഗിക്കാത്ത ഒരു പാസ്‌വേഡ് തിരഞ്ഞെടുക്കുക.',
    },
    'new_password': {
      AppLanguage.english: 'New Password',
      AppLanguage.malayalam: 'പുതിയ പാസ്‌വേഡ്',
    },
    'update_password': {
      AppLanguage.english: 'Update Password',
      AppLanguage.malayalam: 'പാസ്‌വേഡ് പുതുക്കുക',
    },
    'password_updated': {
      AppLanguage.english: 'Password updated',
      AppLanguage.malayalam: 'പാസ്‌വേഡ് പുതുക്കി',
    },
    'password_updated_hint': {
      AppLanguage.english: 'Please log in with your new password.',
      AppLanguage.malayalam: 'പുതിയ പാസ്‌വേഡ് ഉപയോഗിച്ച് പ്രവേശിക്കുക.',
    },
    'no_messages_yet': {
      AppLanguage.english: 'No messages yet',
      AppLanguage.malayalam: 'ഇതുവരെ സന്ദേശങ്ങൾ ഇല്ല',
    },
    'ratings_reviews': {
      AppLanguage.english: 'Ratings & Reviews',
      AppLanguage.malayalam: 'റേറ്റിംഗും റിവ്യൂകളും',
    },
    'reviews_label': {
      AppLanguage.english: 'reviews',
      AppLanguage.malayalam: 'റിവ്യൂ',
    },
    'no_reviews_yet': {
      AppLanguage.english: 'No reviews yet. Be the first to rate this worker.',
      AppLanguage.malayalam: 'ഇതുവരെ റിവ്യൂകൾ ഇല്ല. ആദ്യം റേറ്റ് ചെയ്യൂ.',
    },
    'rate_worker': {
      AppLanguage.english: 'Rate this worker',
      AppLanguage.malayalam: 'ഈ തൊഴിലാളിയെ റേറ്റ് ചെയ്യുക',
    },
    'edit_review': {
      AppLanguage.english: 'Edit your review',
      AppLanguage.malayalam: 'റിവ്യൂ തിരുത്തുക',
    },
    'your_rating': {
      AppLanguage.english: 'Your rating',
      AppLanguage.malayalam: 'നിങ്ങളുടെ റേറ്റിംഗ്',
    },
    'write_review_hint': {
      AppLanguage.english: 'Share your experience (optional)',
      AppLanguage.malayalam: 'നിങ്ങളുടെ അനുഭവം പങ്കുവയ്ക്കൂ (ഓപ്ഷണൽ)',
    },
    'submit_review': {
      AppLanguage.english: 'Submit',
      AppLanguage.malayalam: 'സമർപ്പിക്കുക',
    },
    'review_saved': {
      AppLanguage.english: 'Thanks! Your review was saved',
      AppLanguage.malayalam: 'നന്ദി! റിവ്യൂ സേവ് ചെയ്തു',
    },
    'review_deleted': {
      AppLanguage.english: 'Your review was deleted',
      AppLanguage.malayalam: 'റിവ്യൂ ഇല്ലാതാക്കി',
    },
    'delete_review': {
      AppLanguage.english: 'Delete review',
      AppLanguage.malayalam: 'റിവ്യൂ ഇല്ലാതാക്കുക',
    },
    'pick_stars': {
      AppLanguage.english: 'Please tap a star to rate',
      AppLanguage.malayalam: 'റേറ്റ് ചെയ്യാൻ ഒരു നക്ഷത്രം തൊടുക',
    },
    'show_all_reviews': {
      AppLanguage.english: 'Show all reviews',
      AppLanguage.malayalam: 'എല്ലാ റിവ്യൂകളും കാണുക',
    },
    'show_fewer_reviews': {
      AppLanguage.english: 'Show fewer',
      AppLanguage.malayalam: 'കുറച്ച് കാണിക്കുക',
    },
    'you_label': {AppLanguage.english: 'You', AppLanguage.malayalam: 'നിങ്ങൾ'},
    'reviews_load_failed': {
      AppLanguage.english: 'Could not load reviews',
      AppLanguage.malayalam: 'റിവ്യൂകൾ ലോഡ് ചെയ്യാനായില്ല',
    },
    'cancel': {
      AppLanguage.english: 'Cancel',
      AppLanguage.malayalam: 'റദ്ദാക്കുക',
    },
    'delete_account': {
      AppLanguage.english: 'Delete Account',
      AppLanguage.malayalam: 'അക്കൗണ്ട് ഇല്ലാതാക്കുക',
    },
    'delete_account_title': {
      AppLanguage.english: 'Delete your account?',
      AppLanguage.malayalam: 'അക്കൗണ്ട് ഇല്ലാതാക്കണോ?',
    },
    'delete_account_body': {
      AppLanguage.english:
          'This permanently deletes your account, worker listing, photos, reviews and chats. Purchases are not restored. This cannot be undone.',
      AppLanguage.malayalam:
          'ഇത് നിങ്ങളുടെ അക്കൗണ്ട്, തൊഴിലാളി ലിസ്റ്റിംഗ്, ഫോട്ടോകൾ, റിവ്യൂകൾ, ചാറ്റുകൾ എന്നിവ എന്നെന്നേക്കുമായി ഇല്ലാതാക്കും. വാങ്ങലുകൾ തിരികെ ലഭിക്കില്ല. ഇത് പഴയപടിയാക്കാനാവില്ല.',
    },
    'delete_account_confirm': {
      AppLanguage.english: 'Yes, delete',
      AppLanguage.malayalam: 'അതെ, ഇല്ലാതാക്കുക',
    },
    'account_deleted': {
      AppLanguage.english: 'Your account was deleted',
      AppLanguage.malayalam: 'നിങ്ങളുടെ അക്കൗണ്ട് ഇല്ലാതാക്കി',
    },
    'err_delete_account': {
      AppLanguage.english: 'Could not delete your account. Please try again.',
      AppLanguage.malayalam:
          'അക്കൗണ്ട് ഇല്ലാതാക്കാനായില്ല. വീണ്ടും ശ്രമിക്കുക.',
    },
    'own_listing_no_rate': {
      AppLanguage.english: 'You cannot rate your own profile',
      AppLanguage.malayalam: 'സ്വന്തം പ്രൊഫൈലിന് റേറ്റ് ചെയ്യാനാവില്ല',
    },
    'rating_hint_half': {
      AppLanguage.english: 'Tap or slide on the stars. Half stars work too.',
      AppLanguage.malayalam:
          'നക്ഷത്രങ്ങളിൽ തൊടുകയോ നീക്കുകയോ ചെയ്യുക. പകുതി നക്ഷത്രവും നൽകാം.',
    },
    'search_chats': {
      AppLanguage.english: 'Search chats',
      AppLanguage.malayalam: 'ചാറ്റുകൾ തിരയുക',
    },
    'no_chats_match': {
      AppLanguage.english: 'No matching chats',
      AppLanguage.malayalam: 'യോജിക്കുന്ന ചാറ്റുകളില്ല',
    },
    'delete_chat': {
      AppLanguage.english: 'Delete chat',
      AppLanguage.malayalam: 'ചാറ്റ് ഇല്ലാതാക്കുക',
    },
    'delete_chat_title': {
      AppLanguage.english: 'Delete this chat?',
      AppLanguage.malayalam: 'ഈ ചാറ്റ് ഇല്ലാതാക്കണോ?',
    },
    'delete_chat_body': {
      AppLanguage.english:
          'All messages in this chat will be removed for you. The other person will still have them. This cannot be undone.',
      AppLanguage.malayalam:
          'ഈ ചാറ്റിലെ എല്ലാ സന്ദേശങ്ങളും നിങ്ങൾക്ക് നീക്കം ചെയ്യപ്പെടും. മറ്റേയാൾക്ക് അവ തുടർന്നും കാണാം. ഇത് പഴയപടിയാക്കാനാവില്ല.',
    },
    'chat_deleted': {
      AppLanguage.english: 'Chat deleted',
      AppLanguage.malayalam: 'ചാറ്റ് ഇല്ലാതാക്കി',
    },
    'err_delete_chat': {
      AppLanguage.english: 'Could not delete the chat. Please try again.',
      AppLanguage.malayalam: 'ചാറ്റ് ഇല്ലാതാക്കാനായില്ല. വീണ്ടും ശ്രമിക്കുക.',
    },
    'block': {
      AppLanguage.english: 'Block',
      AppLanguage.malayalam: 'ബ്ലോക്ക് ചെയ്യുക',
    },
    'unblock': {
      AppLanguage.english: 'Unblock',
      AppLanguage.malayalam: 'അൺബ്ലോക്ക് ചെയ്യുക',
    },
    'block_title': {
      AppLanguage.english: 'Block this contact?',
      AppLanguage.malayalam: 'ഈ കോൺടാക്റ്റ് ബ്ലോക്ക് ചെയ്യണോ?',
    },
    'block_body': {
      AppLanguage.english:
          'Neither of you will be able to send messages or call until you unblock. They will see that you blocked them.',
      AppLanguage.malayalam:
          'അൺബ്ലോക്ക് ചെയ്യുന്നതുവരെ രണ്ടുപേർക്കും സന്ദേശം അയയ്ക്കാനോ വിളിക്കാനോ കഴിയില്ല. നിങ്ങൾ ബ്ലോക്ക് ചെയ്തെന്ന് അവർക്ക് കാണാം.',
    },
    'you_blocked': {
      AppLanguage.english: 'You blocked this contact',
      AppLanguage.malayalam: 'നിങ്ങൾ ഈ കോൺടാക്റ്റ് ബ്ലോക്ക് ചെയ്തു',
    },
    'blocked_you': {
      AppLanguage.english: '{name} has blocked you',
      AppLanguage.malayalam: '{name} നിങ്ങളെ ബ്ലോക്ക് ചെയ്തു',
    },
    'contact_blocked': {
      AppLanguage.english: 'Contact blocked',
      AppLanguage.malayalam: 'കോൺടാക്റ്റ് ബ്ലോക്ക് ചെയ്തു',
    },
    'contact_unblocked': {
      AppLanguage.english: 'Contact unblocked',
      AppLanguage.malayalam: 'കോൺടാക്റ്റ് അൺബ്ലോക്ക് ചെയ്തു',
    },
    'err_block': {
      AppLanguage.english: 'Could not update the block. Please try again.',
      AppLanguage.malayalam: 'ബ്ലോക്ക് മാറ്റാനായില്ല. വീണ്ടും ശ്രമിക്കുക.',
    },
  };

  static String of(BuildContext context, String key) {
    final lang = context.watch<LanguageProvider>().language;
    return _table[key]?[lang] ?? key;
  }

  static String read(BuildContext context, String key) {
    final lang = context.read<LanguageProvider>().language;
    return _table[key]?[lang] ?? key;
  }
}
