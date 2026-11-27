import 'package:flutter/material.dart';
import 'nearby_page.dart';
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
    required this.code,
    required this.name,
    required this.nameBn,
    required this.district,
    required this.division,
    required this.address,
    required this.type,
  });

  final String id, code, name, nameBn, district, division, address, type;
  static const sourceUrl =
      'https://hris.mohfw.gov.bd/public/facility-registry/reports/organization-list';
}

// Imported from the publicly visible DGHS / Ministry of Health Facility Registry.
// Only records directly visible in the official registry pages are included here.
// Phone numbers, coordinates and service availability are intentionally omitted
// unless separately verified. This is a starter import, not the complete registry.
const hospitals = <Hospital>[
  Hospital(id: '10000006', code: '10000006', name: 'National Institute Of Cancer Research And Hospital (NICR&H)', nameBn: 'জাতীয় ক্যান্সার গবেষণা ইনস্টিটিউট ও হাসপাতাল', district: 'Dhaka', division: 'Dhaka', address: 'Mohakhali, Dhaka', type: 'Postgraduate Institute & Hospital'),
  Hospital(id: '10000007', code: '10000007', name: 'National Institute Of Cardiovascular Disease (NICVD)', nameBn: 'জাতীয় হৃদরোগ ইনস্টিটিউট', district: 'Dhaka', division: 'Dhaka', address: 'Sher-e-Bangla Nagar, Dhaka', type: 'Postgraduate Institute & Hospital'),
  Hospital(id: '10000008', code: '10000008', name: 'National Institute of Diseases of the Chest & Hospital (NIDCH)', nameBn: 'জাতীয় বক্ষব্যাধি ইনস্টিটিউট ও হাসপাতাল', district: 'Dhaka', division: 'Dhaka', address: 'Dhaka', type: 'Postgraduate Institute & Hospital'),
  Hospital(id: '10000009', code: '10000009', name: 'National Institute of Kidney Disease and Urology (NIKDU)', nameBn: 'জাতীয় কিডনি ডিজিজেজ এন্ড ইউরোলজি ইনস্টিটিউট', district: 'Dhaka', division: 'Dhaka', address: 'Sher-e-Bangla Nagar, Dhaka', type: 'Postgraduate Institute & Hospital'),
  Hospital(id: '10000010', code: '10000010', name: 'National Institute Of Mental Health (NIMH)', nameBn: 'জাতীয় মানসিক স্বাস্থ্য ইনস্টিটিউট', district: 'Dhaka', division: 'Dhaka', address: 'Sher-e-Bangla Nagar, Dhaka', type: 'Postgraduate Institute & Hospital'),
  Hospital(id: '10000011', code: '10000011', name: 'National Institute Of Ophthalmology (NIO)', nameBn: 'জাতীয় চক্ষু বিজ্ঞান ইনস্টিটিউট ও হাসপাতাল', district: 'Dhaka', division: 'Dhaka', address: 'Mohammadpur, Dhaka', type: 'Postgraduate Institute & Hospital'),
  Hospital(id: '10000013', code: '10000013', name: 'National Institute of Traumatology and Orthopaedic Rehabilitation (NITOR)', nameBn: 'জাতীয় অর্থোপেডিক হাসপাতাল ও পুনর্বাসন প্রতিষ্ঠান (নিটোর)', district: 'Dhaka', division: 'Dhaka', address: 'Sher-e-Bangla Nagar, Dhaka', type: 'Postgraduate Institute & Hospital'),
  Hospital(id: '10000014', code: '10000014', name: 'National Center For Control Of Rheumatic Fever & Heart Disease', nameBn: 'জাতীয় বাতজ্বর ও হৃদরোগ নিয়ন্ত্রণ কেন্দ্র', district: 'Dhaka', division: 'Dhaka', address: 'Dhaka', type: 'Specialized Health Center'),
  Hospital(id: '10000020', code: '10000020', name: 'Bangladesh Secretariat Clinic', nameBn: 'বাংলাদেশ সচিবালয় ক্লিনিক', district: 'Dhaka', division: 'Dhaka', address: 'Paltan, Dhaka', type: 'Other Hospital'),
  Hospital(id: '10000024', code: '10000024', name: 'National Asthma Center', nameBn: 'জাতীয় অ্যাজমা সেন্টার', district: 'Dhaka', division: 'Dhaka', address: 'Mohakhali, Dhaka', type: 'Specialized Health Center'),
  Hospital(id: '10000028', code: '10000028', name: 'Dhaka Dental College Hospital', nameBn: 'ঢাকা ডেন্টাল কলেজ হাসপাতাল', district: 'Dhaka', division: 'Dhaka', address: 'Mirpur, Dhaka', type: 'Dental College Hospital'),
  Hospital(id: '10000031', code: '10000031', name: 'Dhaka Leprosy Hospital', nameBn: 'ঢাকা কুষ্ঠ হাসপাতাল', district: 'Dhaka', division: 'Dhaka', address: 'Dhaka', type: 'Leprosy Hospital'),
  Hospital(id: '10000033', code: '10000033', name: 'Dhaka Medical College Hospital', nameBn: 'ঢাকা মেডিকেল কলেজ হাসপাতাল', district: 'Dhaka', division: 'Dhaka', address: 'Shahbag, Dhaka', type: 'Medical College Hospital'),
  Hospital(id: '10000034', code: '10000034', name: 'Sarkari Karmachari Hospital', nameBn: 'সরকারি কর্মচারী হাসপাতাল', district: 'Dhaka', division: 'Dhaka', address: 'Fulbaria, Dhaka', type: 'Special Purpose Hospital'),
  Hospital(id: '10000051', code: '10000051', name: 'Shaheed Suhrawardy Medical College Hospital', nameBn: 'শহীদ সোহরাওয়ার্দী মেডিকেল কলেজ হাসপাতাল', district: 'Dhaka', division: 'Dhaka', address: 'Dhaka', type: 'Medical College Hospital'),
  Hospital(id: '10000054', code: '10000054', name: 'Shyamoli 250 Bed TB Hospital', nameBn: '২৫০ শয্যা বিশিষ্ট যক্ষ্মা হাসপাতাল', district: 'Dhaka', division: 'Dhaka', address: 'Shyamoli, Dhaka', type: 'Specialized Hospital'),
  Hospital(id: '10000056', code: '10000056', name: 'Sir Salimullah Medical College Mitford Hospital', nameBn: 'স্যার সলিমুল্লাহ মেডিকেল কলেজ মিটফোর্ড হাসপাতাল', district: 'Dhaka', division: 'Dhaka', address: 'Kotwali, Dhaka', type: 'Medical College Hospital'),
  Hospital(id: '10000057', code: '10000057', name: 'Tejgaon Health Complex', nameBn: 'তেজগাঁও স্বাস্থ্য কমপ্লেক্স', district: 'Dhaka', division: 'Dhaka', address: 'Tejgaon, Dhaka', type: '31-bed Hospital'),
  Hospital(id: '10000058', code: '10000058', name: 'TB Control And Training Institute', nameBn: 'টিবি কন্ট্রোল এন্ড ট্রেনিং ইনস্টিটিউট', district: 'Dhaka', division: 'Dhaka', address: 'Kotwali, Dhaka', type: 'Chest Disease Hospital'),
  Hospital(id: '10000409', code: '10000409', name: 'Trishal Upazila Health Complex', nameBn: 'ত্রিশাল উপজেলা স্বাস্থ্য কমপ্লেক্স', district: 'Mymensingh', division: 'Mymensingh', address: 'Trishal, Mymensingh', type: 'Upazila Health Complex'),
  Hospital(id: '10000660', code: '10000660', name: 'Ruma Upazila Health Complex', nameBn: 'রুমা উপজেলা স্বাস্থ্য কমপ্লেক্স', district: 'Bandarban', division: 'Chattogram', address: 'Ruma, Bandarban', type: 'Upazila Health Complex'),
  Hospital(id: '10000661', code: '10000661', name: 'Thanchi Upazila Health Complex', nameBn: 'থানচি উপজেলা স্বাস্থ্য কমপ্লেক্স', district: 'Bandarban', division: 'Chattogram', address: 'Thanchi, Bandarban', type: 'Upazila Health Complex'),
  Hospital(id: '10000663', code: '10000663', name: 'Akhaura Upazila Health Complex', nameBn: 'আখাউড়া উপজেলা স্বাস্থ্য কমপ্লেক্স', district: 'Brahmanbaria', division: 'Chattogram', address: 'Akhaura, Brahmanbaria', type: 'Upazila Health Complex'),
];

const bangladeshDistricts = <String>['Bagerhat','Bandarban','Barguna','Barishal','Bhola','Bogura','Brahmanbaria','Chandpur','Chattogram','Chapainawabganj','Chuadanga','Cox\'s Bazar','Cumilla','Dhaka','Dinajpur','Faridpur','Feni','Gaibandha','Gazipur','Gopalganj','Habiganj','Jamalpur','Jashore','Jhalokati','Jhenaidah','Joypurhat','Khagrachhari','Khulna','Kishoreganj','Kurigram','Kushtia','Lakshmipur','Lalmonirhat','Madaripur','Magura','Manikganj','Meherpur','Moulvibazar','Munshiganj','Mymensingh','Naogaon','Narail','Narayanganj','Narsingdi','Natore','Netrokona','Nilphamari','Noakhali','Pabna','Panchagarh','Patuakhali','Pirojpur','Rajbari','Rajshahi','Rangamati','Rangpur','Satkhira','Shariatpur','Sherpur','Sirajganj','Sunamganj','Sylhet','Tangail','Thakurgaon'];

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

  List<String> get districts => ['All', ...bangladeshDistricts];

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
      final matchesTab = _tab != 2 || _favorites.contains(h.id);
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
        child: _tab == 3 ? const _AboutPage() : _tab == 1 ? const NearbyPage() : Column(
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
          NavigationDestination(icon: Icon(Icons.near_me_outlined), selectedIcon: Icon(Icons.near_me), label: 'কাছাকাছি'),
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
              Text('DGHS রেজিস্ট্রি কোড: ${hospital.code}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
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

  Future<void> _openRegistry(BuildContext context) async {
    final uri = Uri.parse(Hospital.sourceUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('সরকারি রেজিস্ট্রি খোলা যায়নি')));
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
        _InfoRow(icon: Icons.location_on_outlined, title: 'ঠিকানা / এলাকা', value: hospital.address),
        _InfoRow(icon: Icons.map_outlined, title: 'জেলা / বিভাগ', value: '${hospital.district} / ${hospital.division}'),
        _InfoRow(icon: Icons.category_outlined, title: 'রেজিস্ট্রিতে প্রতিষ্ঠানের ধরন', value: hospital.type),
        _InfoRow(icon: Icons.verified_outlined, title: 'সরকারি রেজিস্ট্রি কোড', value: hospital.code),
        const SizedBox(height: 10),
        const Text('ফোন নম্বর, সুনির্দিষ্ট সেবা ও বর্তমান কার্যক্রম আলাদাভাবে যাচাই করা হয়নি। যাওয়ার আগে হাসপাতালের সঙ্গে যোগাযোগ করে নিশ্চিত হন।', style: TextStyle(color: Colors.deepOrange)),
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: () => _openMap(context), icon: const Icon(Icons.directions), label: const Text('Google Maps-এ খুঁজুন')),
        OutlinedButton.icon(onPressed: onFavorite, icon: Icon(favorite ? Icons.favorite : Icons.favorite_border), label: Text(favorite ? 'পছন্দ থেকে সরান' : 'পছন্দের তালিকায় রাখুন')),
        TextButton.icon(onPressed: () => _openRegistry(context), icon: const Icon(Icons.open_in_new), label: const Text('সরকারি DGHS রেজিস্ট্রি দেখুন')),
        const SizedBox(height: 14),
        const Text('তথ্যসূত্র: স্বাস্থ্য মন্ত্রণালয় / DGHS Facility Registry. এই সংস্করণে সরকারি রেজিস্ট্রির প্রকাশ্য পৃষ্ঠায় দেখা কিছু সক্রিয় রেকর্ড যুক্ত করা হয়েছে; এটি সম্পূর্ণ জাতীয় তালিকা নয়। এটি জরুরি চিকিৎসা বা জাতীয় জরুরি সেবা ৯৯৯-এর বিকল্প নয়।', style: TextStyle(fontSize: 12, color: Colors.black54)),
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
    Text('এই MVP-তে সরকারি DGHS Facility Registry-এর প্রকাশ্য তালিকা থেকে বাংলাদেশের ৬৪ জেলার ডিরেক্টরি এবং কিছু সক্রিয় স্বাস্থ্যসেবা প্রতিষ্ঠানের রেকর্ড যুক্ত হয়েছে। হাসপাতালের পূর্ণ তালিকা এখনো সম্পূর্ণ নয়। ফোন, সেবা ও বর্তমান কার্যক্রম হাসপাতালের সঙ্গে যাচাই করুন। জরুরি অবস্থায় ৯৯৯ বা নিকটস্থ জরুরি বিভাগে যোগাযোগ করুন।', style: TextStyle(color: Colors.black54)),
    SizedBox(height: 12),
    SelectableText(Hospital.sourceUrl, style: TextStyle(fontSize: 11, color: Color(0xFF087E8B))),
  ]);
}
