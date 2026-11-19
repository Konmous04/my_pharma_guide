import 'package:flutter/material.dart';
import 'package:my_pharma_guide/models/medicines.dart';
import 'package:my_pharma_guide/models/my_user.dart';
import 'package:my_pharma_guide/screens/alarms/alarms.dart';
import 'package:my_pharma_guide/screens/saved/saved.dart';
import 'package:my_pharma_guide/screens/settings/settings.dart';
import 'package:my_pharma_guide/services/auth.dart';
import 'package:my_pharma_guide/shared/guest_buttons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:my_pharma_guide/services/database.dart';
import 'med_list.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Future<void> openGoogleMaps(String search) async{
    final Uri googleMapsUrl = Uri.https(
      'www.google.com',
      '/maps/search/',
      {'api': '1', 'query': search},
    );

    if (await canLaunchUrl(googleMapsUrl)){
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else{
      print('error while opening google maps');
    }
  }

  int _selectedIndex = 0;

  final List<Widget> _pages = [
    MedList(),
    Saved(),
    Alarms(),
  ];

  @override
  Widget build(BuildContext context) {

    final user = Provider.of<MyUser>(context);
    final bool isAnon = user.isAnonymous;

    String displayName = user.username ?? '';
    if(displayName.length > 12){
      displayName = '${displayName.substring(0, 12)}...';
    }

    return StreamProvider<List<Medicines>>.value(
      value: DatabaseService().medicines,
      initialData: const [],
      child: Scaffold(
        backgroundColor: Colors.grey[400],
        extendBody: true,
        appBar: AppBar(
          title: const Text(
            'My Pharma Guide',
            style: TextStyle(
                fontSize: 25.0,
                letterSpacing: 1.0,
                fontWeight: FontWeight.bold
            ),
          ),
          backgroundColor: Colors.grey[500],
          elevation: 0.0,
          centerTitle: true,
        ),
        drawer: Drawer(
          child: Container(
            color: Colors.grey[350],
            child: ListView(
              children: [
                Center(
                  child: isAnon ? GuestButtons() : Padding(
                    padding: const EdgeInsets.fromLTRB(15.0, 10.0, 15.0, 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Hi, $displayName',
                          style: TextStyle(
                            fontSize: 20.0,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            color: Colors.black,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsPage()));
                          },
                          icon: Icon(Icons.settings),
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(
                  thickness: 1.5,
                  color: Colors.grey[200],
                ),
                const SizedBox(height: 10.0,),
                ListTile(
                  leading: const Icon(Icons.home),
                  title: const Text('Home'),
                  onTap: () => Navigator.pop(context),
                ),
                ListTile(
                  leading: const Icon(Icons.medical_services),
                  title: const Text('Nearby Pharmacies'),
                  onTap: () {
                    Navigator.pop(context);
                    openGoogleMaps('Φαρμακεία');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.local_hospital),
                  title: const Text('Nearby Hospitals'),
                  onTap: () {
                    Navigator.pop(context);
                    openGoogleMaps('Νοσοκομεία');
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.logout_outlined,
                    color: Colors.red[800],
                  ),
                  title: Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.red[800],
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    await AuthService().signOut();
                  },
                ),
              ],
            ),
          ),
        ),
        body: _pages[_selectedIndex],
        bottomNavigationBar: SafeArea(
          child: Container(
            height: 50.0,
            margin: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 20.0),
            decoration: BoxDecoration(
              color: Colors.white70,
              borderRadius: BorderRadius.circular(50.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 12.0,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(
                  index: 0,
                  filledIcon: Icons.home,
                  outlinedIcon: Icons.home_outlined,
                ),
                _buildNavItem(
                  index: 1,
                  filledIcon: Icons.bookmark,
                  outlinedIcon: Icons.bookmark_border,
                ),
                _buildNavItem(
                  index: 2,
                  filledIcon: Icons.access_time_filled,
                  outlinedIcon: Icons.access_time,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData filledIcon,
    required IconData outlinedIcon,
  }) {
    final bool isSelected = _selectedIndex==index;

    return IconButton(
      onPressed: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      icon: Icon(
        isSelected ? filledIcon : outlinedIcon,
        color: Colors.black54,
        size: 28.0,
      ),
    );
  }
}
