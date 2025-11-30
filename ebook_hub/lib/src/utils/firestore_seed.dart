import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> seedInitialData() async {
  final db = FirebaseFirestore.instance;

  final cseYears = [
    {'label': '1st year 1st sem', 'code': 'cse_y1_s1'},
    {'label': '1st year 2nd sem', 'code': 'cse_y1_s2'},
    {'label': '2nd year 1st sem', 'code': 'cse_y2_s1'},
    {'label': '2nd year 2nd sem', 'code': 'cse_y2_s2'},
    {'label': '3rd year 1st sem', 'code': 'cse_y3_s1'},
    {'label': '3rd year 2nd sem', 'code': 'cse_y3_s2'},
    {'label': '4th year 1st sem', 'code': 'cse_y4_s1'},
    {'label': '4th year 2nd sem', 'code': 'cse_y4_s2'},
  ];
  final physicsYears = [
    {'label': '1st year', 'code': 'phy_y1'},
    {'label': '2nd year', 'code': 'phy_y2'},
  ];

  await db.collection('departments').doc('CSE').set({
    'name': 'CSE',
    'years': cseYears,
  });
  await db.collection('departments').doc('IIT').set({
    'name': 'IIT',
    'years': cseYears,
  });
  await db.collection('departments').doc('Physics').set({
    'name': 'Physics',
    'years': physicsYears,
  });
  await db.collection('departments').doc('Chemistry').set({
    'name': 'Chemistry',
    'years': physicsYears,
  });
  await db.collection('departments').doc('Pharmacy').set({
    'name': 'Pharmacy',
    'years': cseYears,
  });

  final c1 = await db.collection('courses').add({
    'departmentId': 'CSE',
    'yearCode': 'cse_y3_s1',
    'title': 'Data Telecommunication',
    'code': 'CSE-321',
    'tags': ['SPL', 'Networking'],
    'isTutorialAvailable': true,
  });
  await db.collection('books').add({
    'courseId': c1.id,
    'title': 'Networking Essentials',
    'author': 'Tanenbaum',
    'isFree': false,
    'priceBDT': 50,
    'rentalHours': 6,
    'storagePath': 'secure_pdfs/cse321/networking_essentials.pdf',
    'previewPages': 5,
    'watermark': 'juniv | {registrationNumber}',
  });
  await db.collection('tutorials').add({
    'courseId': c1.id,
    'title': 'Midterm Tutorials Set A',
    'pdfPath': 'previews/cse321/tutorial_set_a.pdf',
    'isFree': true,
  });
}
