import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/app_export.dart';
import './widgets/call_options_bottom_sheet.dart';
import './widgets/contact_list_item.dart';
import './widgets/empty_state_widget.dart';
import './widgets/fast_scroll_indicator.dart';
import './widgets/manual_entry_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/section_header_widget.dart';

class ContactSelection extends StatefulWidget {
  const ContactSelection({Key? key}) : super(key: key);

  @override
  State<ContactSelection> createState() => _ContactSelectionState();
}

class _ContactSelectionState extends State<ContactSelection> {
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _allContacts = [];
  List<Map<String, dynamic>> _filteredContacts = [];
  Map<String, List<Map<String, dynamic>>> _groupedContacts = {};
  List<String> _sectionLetters = [];
  String _searchQuery = '';
  bool _isLoading = false;
  bool _hasContactsPermission = false;
  String? _activeLetter;
  bool _isInitialLoad = true;

  // Mock contacts data
  final List<Map<String, dynamic>> _mockContacts = [
    {
      "id": 1,
      "name": "Alice Johnson",
      "phoneNumber": "+1 (555) 123-4567",
      "preferredLanguage": "EN",
      "isOnline": true,
      "profileImage":
          "https://images.unsplash.com/photo-1637562772116-e01cda44fce8",
      "semanticLabel":
          "Professional headshot of a woman with shoulder-length brown hair wearing a navy blazer against a white background"
    },
    {
      "id": 2,
      "name": "Bob Martinez",
      "phoneNumber": "+1 (555) 234-5678",
      "preferredLanguage": "ES",
      "isOnline": false,
      "profileImage":
          "https://images.unsplash.com/flagged/photo-1572561701232-6c3bc9ef5aea",
      "semanticLabel":
          "Portrait of a Hispanic man with short black hair and beard wearing a white shirt, smiling at camera"
    },
    {
      "id": 3,
      "name": "Catherine Lee",
      "phoneNumber": "+1 (555) 345-6789",
      "preferredLanguage": "KO",
      "isOnline": true,
      "profileImage":
          "https://images.unsplash.com/photo-1686486498641-75625af3efb4",
      "semanticLabel":
          "Asian woman with long black hair wearing glasses and a light blue sweater, professional headshot"
    },
    {
      "id": 4,
      "name": "David Wilson",
      "phoneNumber": "+1 (555) 456-7890",
      "preferredLanguage": "EN",
      "isOnline": true,
      "profileImage":
          "https://images.unsplash.com/photo-1706823906110-40052599e7d3",
      "semanticLabel":
          "Professional photo of a man with short brown hair wearing a dark suit and tie against gray background"
    },
    {
      "id": 5,
      "name": "Emma Thompson",
      "phoneNumber": "+1 (555) 567-8901",
      "preferredLanguage": "FR",
      "isOnline": false,
      "profileImage":
          "https://images.unsplash.com/photo-1679309252532-de2d31754e56",
      "semanticLabel":
          "Young woman with curly blonde hair wearing a white top, smiling naturally in outdoor lighting"
    },
    {
      "id": 6,
      "name": "Frank Chen",
      "phoneNumber": "+1 (555) 678-9012",
      "preferredLanguage": "ZH",
      "isOnline": true,
      "profileImage":
          "https://images.unsplash.com/photo-1687256457585-3608dfa736c5",
      "semanticLabel":
          "Asian man with short black hair wearing a gray sweater, professional portrait with neutral expression"
    },
    {
      "id": 7,
      "name": "Grace Rodriguez",
      "phoneNumber": "+1 (555) 789-0123",
      "preferredLanguage": "ES",
      "isOnline": true,
      "profileImage":
          "https://images.unsplash.com/photo-1575090973814-063b180ffef9",
      "semanticLabel":
          "Latina woman with long dark hair wearing a red blouse, professional headshot with warm smile"
    },
    {
      "id": 8,
      "name": "Henry Kim",
      "phoneNumber": "+1 (555) 890-1234",
      "preferredLanguage": "KO",
      "isOnline": false,
      "profileImage":
          "https://images.unsplash.com/photo-1502203400771-90c22026476a",
      "semanticLabel":
          "Korean man with neat black hair wearing a white dress shirt, professional business portrait"
    },
    {
      "id": 9,
      "name": "Isabella Garcia",
      "phoneNumber": "+1 (555) 901-2345",
      "preferredLanguage": "ES",
      "isOnline": true,
      "profileImage":
          "https://images.unsplash.com/photo-1734102025619-9c2ae6660911",
      "semanticLabel":
          "Young Hispanic woman with wavy brown hair wearing a denim jacket, casual portrait with bright smile"
    },
    {
      "id": 10,
      "name": "James Anderson",
      "phoneNumber": "+1 (555) 012-3456",
      "preferredLanguage": "EN",
      "isOnline": false,
      "profileImage":
          "https://images.unsplash.com/photo-1631894862790-b8bf1598eb85",
      "semanticLabel":
          "Middle-aged man with graying hair and beard wearing a navy blue shirt, professional headshot"
    }
  ];

  @override
  void initState() {
    super.initState();
    _initializeContacts();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeContacts() async {
    // Check if permission was already granted
    if (_isInitialLoad) {
      final status = await Permission.contacts.status;
      if (status.isGranted) {
        setState(() {
          _hasContactsPermission = true;
        });
        await _loadContacts();
        setState(() {
          _isLoading = false;
        });
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    // Request contacts permission
    await _requestContactsPermission();

    // Load contacts (using mock data for demo)
    if (_hasContactsPermission) {
      await _loadContacts();
    }

    setState(() {
      _isLoading = false;
      _isInitialLoad = false;
    });
  }

  Future<void> _requestContactsPermission() async {
    final status = await Permission.contacts.request();
    setState(() {
      _hasContactsPermission = status.isGranted;
    });

    if (!status.isGranted) {
      _showPermissionDialog();
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Contacts Permission Required'),
        content: Text(
          'Callalo needs access to your contacts to help you make calls. Please grant permission in Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text('Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadContacts() async {
    // In a real app, you would load contacts from the device
    // For demo purposes, we're using mock data
    _allContacts = List.from(_mockContacts);
    _filteredContacts = List.from(_allContacts);
    _groupContacts();
  }

  void _groupContacts() {
    _groupedContacts.clear();
    _sectionLetters.clear();

    for (final contact in _filteredContacts) {
      final String name = contact['name'] ?? '';
      if (name.isNotEmpty) {
        final String firstLetter = name[0].toUpperCase();
        if (!_groupedContacts.containsKey(firstLetter)) {
          _groupedContacts[firstLetter] = [];
          _sectionLetters.add(firstLetter);
        }
        _groupedContacts[firstLetter]!.add(contact);
      }
    }

    // Sort sections alphabetically
    _sectionLetters.sort();

    // Sort contacts within each section
    _groupedContacts.forEach((key, contacts) {
      contacts.sort((a, b) => (a['name'] ?? '').compareTo(b['name'] ?? ''));
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredContacts = List.from(_allContacts);
      } else {
        _filteredContacts = _allContacts.where((contact) {
          final name = (contact['name'] ?? '').toLowerCase();
          final phone = (contact['phoneNumber'] ?? '').toLowerCase();
          final language = (contact['preferredLanguage'] ?? '').toLowerCase();
          final searchLower = query.toLowerCase();

          return name.contains(searchLower) ||
              phone.contains(searchLower) ||
              language.contains(searchLower);
        }).toList();
      }
      _groupContacts();
    });
  }

  void _onLetterTap(String letter) {
    final index = _sectionLetters.indexOf(letter);
    if (index != -1) {
      // Calculate approximate scroll position
      double position = 0;
      for (int i = 0; i < index; i++) {
        final sectionLetter = _sectionLetters[i];
        final contactCount = _groupedContacts[sectionLetter]?.length ?? 0;
        position += 60 + (contactCount * 80); // Header height + contact items
      }

      _scrollController.animateTo(
        position,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      setState(() {
        _activeLetter = letter;
      });

      // Reset active letter after animation
      Future.delayed(Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _activeLetter = null;
          });
        }
      });
    }
  }

  void _onContactTap(Map<String, dynamic> contact) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CallOptionsBottomSheet(
        contact: contact,
        onCallInitiated: (callType, language) {
          _initiateCall(contact, callType, language);
        },
      ),
    );
  }

  void _initiateCall(
      Map<String, dynamic> contact, String callType, String language) {
    // Update contact's preferred language
    final contactIndex =
        _allContacts.indexWhere((c) => c['id'] == contact['id']);
    if (contactIndex != -1) {
      setState(() {
        _allContacts[contactIndex]['preferredLanguage'] = language;
      });
    }

    // Navigate to video call interface
    Navigator.pushNamed(
      context,
      '/video-call-interface',
      arguments: {
        'contact': contact,
        'callType': callType,
        'language': language,
      },
    );
  }

  void _onManualCall(String phoneNumber, String countryCode) {
    final contact = {
      'id': DateTime.now().millisecondsSinceEpoch,
      'name': phoneNumber,
      'phoneNumber': phoneNumber,
      'preferredLanguage': 'EN',
      'isOnline': false,
      'profileImage': '',
      'semanticLabel': 'Manual entry contact',
    };

    _onContactTap(contact);
  }

  void _onVideoCall(Map<String, dynamic> contact) {
    _initiateCall(contact, 'video', contact['preferredLanguage'] ?? 'EN');
  }

  void _onVoiceCall(Map<String, dynamic> contact) {
    _initiateCall(contact, 'voice', contact['preferredLanguage'] ?? 'EN');
  }

  void _onEditLanguage(Map<String, dynamic> contact) {
    Navigator.pushNamed(
      context,
      '/language-settings',
      arguments: {'contact': contact},
    );
  }

  void _onEditContact(Map<String, dynamic> contact) {
    // Show edit contact dialog or navigate to edit screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Edit contact: ${contact['name']}')),
    );
  }

  void _onRemoveContact(Map<String, dynamic> contact) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove Contact'),
        content: Text(
            'Are you sure you want to remove ${contact['name']} from your contacts?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _allContacts.removeWhere((c) => c['id'] == contact['id']);
                _filteredContacts.removeWhere((c) => c['id'] == contact['id']);
                _groupContacts();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${contact['name']} removed')),
              );
            },
            child: Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _onBlockContact(Map<String, dynamic> contact) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Block Contact'),
        content: Text(
            'Are you sure you want to block ${contact['name']}? They will not be able to call you.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${contact['name']} blocked')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: Text('Block'),
          ),
        ],
      ),
    );
  }

  void _inviteFriends() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Invite friends feature coming soon!')),
    );
  }

  void _onChatTap(Map<String, dynamic> contact) {
    Navigator.pushNamed(
      context,
      '/chat-screen',
      arguments: {'contact': contact},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Select Contact'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _initializeContacts,
            icon: CustomIconWidget(
              iconName: 'refresh',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading && _isInitialLoad
            ? Center(
                child: CircularProgressIndicator(
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              )
            : !_hasContactsPermission
                ? EmptyStateWidget(
                    title: 'Contacts Permission Required',
                    subtitle:
                        'Grant permission to access your contacts and make calls with real-time translation.',
                    actionText: 'Grant Permission',
                    icon: Icons.contacts_outlined,
                    onActionPressed: _requestContactsPermission,
                  )
                : Column(
                    children: [
                      // Search Bar
                      SearchBarWidget(
                        onSearchChanged: _onSearchChanged,
                        onCancel: () {
                          setState(() {
                            _searchQuery = '';
                            _filteredContacts = List.from(_allContacts);
                            _groupContacts();
                          });
                        },
                      ),

                      // Manual Entry
                      ManualEntryWidget(
                        onCall: _onManualCall,
                      ),

                      // Contact List
                      Expanded(
                        child: _filteredContacts.isEmpty
                            ? _searchQuery.isNotEmpty
                                ? EmptyStateWidget(
                                    title: 'No contacts found',
                                    subtitle:
                                        'Try adjusting your search or invite friends to join Callalo.',
                                    actionText: 'Invite Friends',
                                    icon: Icons.search_off,
                                    onActionPressed: _inviteFriends,
                                  )
                                : EmptyStateWidget(
                                    title: 'No contacts yet',
                                    subtitle:
                                        'Add contacts to start making calls with real-time translation.',
                                    actionText: 'Invite Friends',
                                    icon: Icons.contacts_outlined,
                                    onActionPressed: _inviteFriends,
                                  )
                            : Stack(
                                children: [
                                  ListView.builder(
                                    controller: _scrollController,
                                    itemCount: _sectionLetters.length,
                                    itemBuilder: (context, sectionIndex) {
                                      final letter =
                                          _sectionLetters[sectionIndex];
                                      final contacts =
                                          _groupedContacts[letter] ?? [];

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SectionHeaderWidget(letter: letter),
                                          ...contacts
                                              .map((contact) => ContactListItem(
                                                    contact: contact,
                                                    onTap: () =>
                                                        _onContactTap(contact),
                                                    onVideoCall: () =>
                                                        _onVideoCall(contact),
                                                    onVoiceCall: () =>
                                                        _onVoiceCall(contact),
                                                    onEditLanguage: () =>
                                                        _onEditLanguage(
                                                            contact),
                                                    onEdit: () =>
                                                        _onEditContact(contact),
                                                    onRemove: () =>
                                                        _onRemoveContact(
                                                            contact),
                                                    onBlock: () =>
                                                        _onBlockContact(
                                                            contact),
                                                    onChatTap: () =>
                                                        _onChatTap(contact),
                                                  ))
                                              .toList(),
                                        ],
                                      );
                                    },
                                  ),

                                  // Fast Scroll Indicator
                                  if (_sectionLetters.isNotEmpty)
                                    FastScrollIndicator(
                                      letters: _sectionLetters,
                                      onLetterTap: _onLetterTap,
                                      activeLetter: _activeLetter,
                                    ),
                                ],
                              ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
