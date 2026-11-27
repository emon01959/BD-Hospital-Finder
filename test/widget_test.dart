import 'package:flutter_test/flutter_test.dart';
import 'package:bd_hospital_finder/main.dart';

void main() {
  testWidgets('hospital finder home renders', (tester) async {
    await tester.pumpWidget(const HospitalFinderApp());
    expect(find.text('BD Hospital Finder'), findsOneWidget);
    expect(find.text('বাংলাদেশের হাসপাতাল খুঁজুন'), findsOneWidget);
  });
}
