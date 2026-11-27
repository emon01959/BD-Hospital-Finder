import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const HospitalFinderApp());

class HospitalFinderApp extends StatelessWidget {
  const HospitalFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF087E8B);
    return MaterialApp(
      title: 'BD Hospital Finder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F8FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F8FA),
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class Hospital {
  const Hospital({
    required this.id,
    required this.name,
    required this.nameBn,
    required this.district,
    required this.division,
    required this.address,
    required this.phone,
    required this.type,
    required this.services,
    this.verified = false,
  });

  final String id, name, nameBn, district, division, address, phone, type;
  final List<String> services;
  final bool verified;
}

// Illustrative starter data only. Records must be independently verified
// before being presented as authoritative facility information.
const hospitals = <Hospital>[
  Hospital(
    id: 'sample-dhaka-01',
    name: 'Dhaka Medical College Hospital',
    nameBn: 'ঢাকা মেডিকেল কলেজ হাসপাতাল',
    district: 'Dhaka',
    division: 'Dhaka',
    address: 'Secretariat Road, Dhaka',
    phone: '',
    type: 'Medical College Hospital',
    services: ['Emergency', 'Outdoor', 'Indoor'],
  ),
  Hospital(
    id: 'sample-dhaka-02',
    name: 'National Institute of Traumatology and Orthopaedic Rehabilitation',
    nameBn: 'জাতীয় অর্থোপেডিক হাসপাতাল ও পুনর্বাসন প্রতিষ্ঠান',
    district: 'Dhaka',
    division: 'Dhaka',
    address: 'Sher-e-Bangla Nagar, Dhaka',
    phone: '',
    type: 'Specialized Hospital',
    services: ['Orthopaedics', 'Emergency', 'Rehabilitation'],
  ),
  Hospital(
    id: 'sample-chattogram-01',
    name: 'Chittagong Medical College Hospital',
    nameBn: 'চট্টগ্রাম মেডিকেল কলেজ হাসপাতাল',
    district: 'Chattogram',
    division: 'Chattogram',
    address: 'Panchlaish, Chattogram',
    phone: '',
    type: 'Medical College Hospital',
    services: ['Emergency', 'Outdoor', 'Indoor'],
  ),
  Hospital(
    id: 'sample-rajshahi-01',
    name: 'Rajshahi Medical College Hospital',
    nameBn: 'রাজশাহী মেডিকেল কলেজ হাসপাতাল',
    district: 'Rajshahi',
    division: 'Rajshahi',
    address: 'Medical College Road, Rajshahi',
    phone: '',
    type: 'Medical College Hospital',
    services: ['Emergency', 'Outdoor', 'Indoor'],
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _search = TextEditingController();
  String _district = 'All';
  Set<String> _favorites = {};
  int _tab = 0;

  static const districts = [
    'All', 'Dhaka', 'Chattogram', 'Rajshahi', 'Khulna',
    'Barishal', 'Sylhet', 'Rangpur', 'Mymensingh',
  ];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _search.addListener(() => setState(() {}));
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _favorites = (prefs.getStringList('favorites') ?? []).toSet());
  }

  Future<void> _toggleFavorite(String id) async {
    final next = {..._favorites};
    if (!next.add(id)) next.remove(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', next.toList());
    if (mounted) setState(() => _favorites = next);
  }

  List<Hospital> get _visible {
    final q = _search.text.trim().toLowerCase();
    return hospitals.where((h) {
      final matchesDistrict = _district == 'All' || h.district == _district;
      final matchesText = q.isEmpty || [
        h.name, h.nameBn, h.district, h.division, h.address, h.type,
      ].any((v) => v.toLowerCase().contains(q));
      final matchesTab = _tab != 1 || _favorites.contains(h.id);
      return matchesDistrict && matchesText && matchesTab;
    }).toList();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('BD Hospital Finder', style: TextStyle(fontWeight: FontWeight.w800)),
          Text('বাংলাদেশের হাসপাতাল খুঁজুন', style: TextStyle(fontSize: 12, color: Colors.black54)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Emergency information',
            icon: const Icon(Icons.health_and_safety_outlined),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('জরুরি স্বাস্থ্যসেবা'),
                content: const Text('জরুরি অবস্থায় নিকটস্থ জরুরি বিভাগে যান বা বাংলাদেশের জাতীয় জরুরি সেবা ৯৯৯-এ যোগাযোগ করুন। অ্যাপের তালিকাভুক্ত ফোন নম্বরগুলো যাচাই না করা পর্যন্ত নির্ভর করবেন না।'),
                actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('ঠিক আছে'))],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _tab == 2 ? const _AboutPage() : Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF087E8B), Color(0xFF14A3A3)]),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('সঠিক হাসপাতাল খুঁজুন, দ্রুত তথ্য পান', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Text('নাম, জেলা বা হাসপাতালের ধরন দিয়ে খুঁজুন', style: TextStyle(color: Colors.white70)),
                  ]),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _search,
                  decoration: InputDecoration(
                    hintText: 'হাসপাতালের নাম বা এলাকা লিখুন',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty ? null : IconButton(
                      onPressed: () => _search.clear(), icon: const Icon(Icons.close),
                    ),
                    filled: true, fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: districts.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final value = districts[i];
                      return ChoiceChip(
                        label: Text(value == 'All' ? 'সব জেলা' : value),
                        selected: _district == value,
                        onSelected: (_) => setState(() => _district = value),
                      );
                    },
                  ),
                ),
              ]),
            ),
            Expanded(
              child: _visible.isEmpty
                  ? const Center(child: Text('কোনো হাসপাতাল পাওয়া যায়নি'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: _visible.length,
                      itemBuilder: (context, i) => HospitalCard(
                        hospital: _visible[i],
                        favorite: _favorites.contains(_visible[i].id),
                        onFavorite: () => _toggleFavorite(_visible[i].id),
                      ),
                    ),
            ),
            // Reserved ad placement. Insert a real AdMob banner only after
            // configuring a registered app ID and test/production ad unit IDs.
            const _AdPlaceholder(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.local_hospital_outlined), selectedIcon: Icon(Icons.local_hospital), label: 'হাসপাতাল'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'পছন্দের'),
          NavigationDestination(icon: Icon(Icons.info_outline), label: 'তথ্য'),
        ],
      ),
    );
  }
}

class HospitalCard extends StatelessWidget {
  const HospitalCard({super.key, required this.hospital, required this.favorite, required this.onFavorite});
  final Hospital hospital;
  final bool favorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 11),
      color: Colors.white,
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => HospitalDetailPage(hospital: hospital, favorite: favorite, onFavorite: onFavorite),
        )),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: const Color(0xFFE4F4F4), borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.local_hospital, color: Color(0xFF087E8B)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(hospital.nameBn, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 3),
              Text(hospital.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.black54)),
              const SizedBox(height: 7),
              Text('${hospital.district} • ${hospital.type}', style: const TextStyle(fontSize: 12, color: Color(0xFF087E8B))),
              const SizedBox(height: 5),
              const Text('নমুনা তথ্য • যাচাই করা হয়নি', style: TextStyle(fontSize: 11, color: Colors.deepOrange)),
            ])),
            IconButton(onPressed: onFavorite, icon: Icon(favorite ? Icons.favorite : Icons.favorite_border, color: favorite ? Colors.red : Colors.grey)),
          ]),
        ),
      ),
    );
  }
}

class HospitalDetailPage extends StatelessWidget {
  const HospitalDetailPage({super.key, required this.hospital, required this.favorite, required this.onFavorite});
  final Hospital hospital;
  final bool favorite;
  final VoidCallback onFavorite;

  Future<void> _openMap(BuildContext context) async {
    final query = Uri.encodeComponent('${hospital.name}, ${hospital.address}, Bangladesh');
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('মানচিত্র খোলা যায়নি')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('হাসপাতালের তথ্য')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(height: 130, decoration: BoxDecoration(color: const Color(0xFFE4F4F4), borderRadius: BorderRadius.circular(20)), child: const Icon(Icons.local_hospital, size: 64, color: Color(0xFF087E8B))),
        const SizedBox(height: 18),
        Text(hospital.nameBn, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(hospital.name, style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 14),
        _InfoRow(icon: Icons.location_on_outlined, title: 'ঠিকানা', value: hospital.address),
        _InfoRow(icon: Icons.map_outlined, title: 'জেলা / বিভাগ', value: '${hospital.district} / ${hospital.division}'),
        _InfoRow(icon: Icons.category_outlined, title: 'ধরন', value: hospital.type),
        _InfoRow(icon: Icons.medical_services_outlined, title: 'সেবা', value: hospital.services.join(', ')),
        const SizedBox(height: 10),
        const Text('ফোন নম্বর প্রকাশিত হয়নি বা যাচাই করা হয়নি।', style: TextStyle(color: Colors.deepOrange)),
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: () => _openMap(context), icon: const Icon(Icons.directions), label: const Text('Google Maps-এ খুঁজুন')),
        OutlinedButton.icon(onPressed: onFavorite, icon: Icon(favorite ? Icons.favorite : Icons.favorite_border), label: Text(favorite ? 'পছন্দ থেকে সরান' : 'পছন্দের তালিকায় রাখুন')),
        const SizedBox(height: 14),
        const Text('তথ্য সতর্কতা: এই সংস্করণের রেকর্ডগুলো নমুনা। যাওয়ার আগে হাসপাতালের ঠিকানা, ফোন ও সেবা সংশ্লিষ্ট কর্তৃপক্ষের সঙ্গে যাচাই করুন।', style: TextStyle(fontSize: 12, color: Colors.black54)),
      ]),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, required this.value});
  final IconData icon;
  final String title, value;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: const Color(0xFF087E8B)),
    title: Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
    subtitle: Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
  );
}

class _AdPlaceholder extends StatelessWidget {
  const _AdPlaceholder();
  @override
  Widget build(BuildContext context) => Container(
    height: 54, margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.black12), borderRadius: BorderRadius.circular(12)),
    alignment: Alignment.center,
    child: const Text('বিজ্ঞাপনের স্থান (AdMob সেটআপ বাকি)', style: TextStyle(color: Colors.black45, fontSize: 12)),
  );
}

class _AboutPage extends StatelessWidget {
  const _AboutPage();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: const [
    Icon(Icons.health_and_safety, size: 64, color: Color(0xFF087E8B)),
    SizedBox(height: 12),
    Text('BD Hospital Finder', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    SizedBox(height: 12),
    Text('বাংলাদেশের হাসপাতাল ও স্বাস্থ্যসেবা প্রতিষ্ঠানের তথ্য সহজে খুঁজে পাওয়ার একটি সহায়ক অ্যাপ।', textAlign: TextAlign.center),
    SizedBox(height: 20),
    Text('এই MVP-র তালিকা সম্পূর্ণ নয় এবং নমুনা তথ্য দিয়ে তৈরি। এটি জরুরি চিকিৎসা পরামর্শ বা সরকারি জরুরি সেবার বিকল্প নয়। তথ্য ভুল বা পুরোনো মনে হলে ব্যবহার করার আগে সংশ্লিষ্ট হাসপাতালের সঙ্গে যাচাই করুন।', style: TextStyle(color: Colors.black54)),
  ]);
}
