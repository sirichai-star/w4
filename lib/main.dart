import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // ตรวจสอบว่าชื่อไฟล์นี้ตรงกับของคุณ

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Snack App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
        // *** 1. ใส่สีพื้นหลังหลักของแอปตรงนี้ ***
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: const MyHomePage(title: 'คลังขนมของฉัน'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _sanckNameCtrl = TextEditingController();
  final _snackTypeCtrl = TextEditingController();
  final _snackPriceCtrl = TextEditingController();

  void addSnack() async {
    if (_sanckNameCtrl.text.isEmpty) return; // กันค่าว่างแบบง่าย

    try {
      await FirebaseFirestore.instance.collection("snack").add({
        "snackName": _sanckNameCtrl.text,
        "snackType": _snackTypeCtrl.text,
        "snackPrice": _snackPriceCtrl.text,
        "createdAt": Timestamp.now(), // ใส่เวลาไว้ดึงข้อมูลเรียงกัน
      });

      _sanckNameCtrl.clear();
      _snackTypeCtrl.clear();
      _snackPriceCtrl.clear();

      // แสดงแถบแจ้งเตือนเมื่อบันทึกสำเร็จ
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('บันทึกสำเร็จ!'), backgroundColor: Colors.green),
      );
    } catch (e) {
      print("error : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // --- ส่วนกรอกข้อมูล (พื้นหลังขาว) ---
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white, // พื้นหลังส่วนบนเป็นสีขาว
            child: Column(
              children: [
                TextField(
                  controller: _sanckNameCtrl,
                  decoration: const InputDecoration(labelText: "ชื่อขนม", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _snackTypeCtrl,
                  decoration: const InputDecoration(labelText: "ประเภทขนม", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _snackPriceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "ราคา", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                    onPressed: addSnack,
                    child: const Text("บันทึก"),
                  ),
                ),
              ],
            ),
          ),

          // --- ส่วนแสดงรายการ (พื้นหลังเทาอ่อนจาก Scaffold) ---
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance.collection("snack").snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("เกิดข้อผิดพลาด: ${snapshot.error}"));
                }

                final docs = snapshot.data!.docs;

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.3,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final snackData = docs[index].data();

                    return Card(
                      color: Colors.white, // ตัวการ์ดสีขาว จะเด่นบนพื้นเทา
                      elevation: 2,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SnackDetailPage(snack: snackData),
                            ),
                          );
                        },
                        child: Center(
                          child: Text(
                            snackData["snackName"] ?? "ไม่มีชื่อ",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

class SnackDetailPage extends StatelessWidget {
  final dynamic snack;
  const SnackDetailPage({super.key, required this.snack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("รายละเอียดขนม")),
      body: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("ชื่อ: ${snack['snackName']}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Divider(),
              Text("ประเภท: ${snack['snackType']}"),
              Text("ราคา: ${snack['snackPrice']} บาท"),
            ],
          ),
        ),
      ),
    );
  }
}