import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'package:lottie/lottie.dart';


Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const CompanionCueApp());
}

class CompanionCueApp extends StatelessWidget {
  const CompanionCueApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      theme: ThemeData(

        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
        ),

        scaffoldBackgroundColor: const Color(0xfff5f7fa),

        textTheme: GoogleFonts.poppinsTextTheme(),

        cardTheme: CardThemeData(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),

      ////////////////////////////////////////////////////////////
      /// AUTH CHECK
      ////////////////////////////////////////////////////////////

      home: StreamBuilder<User?>(

        stream: FirebaseAuth.instance.authStateChanges(),

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData) {
            return const DashboardScreen();
          }

          return const LoginScreen();
        },
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// MODERN LOGIN SCREEN
////////////////////////////////////////////////////////////

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  Future<void> login() async {

    setState(() => isLoading = true);

    try {

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login Failed")),
      );

    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(

          gradient: LinearGradient(
            colors: [
              Color(0xff009688),
              Color(0xff4db6ac),
              Color(0xffb2dfdb)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),

        ),

        child: Center(

          child: SingleChildScrollView(

            child: Padding(

              padding: const EdgeInsets.symmetric(horizontal: 28),

              child: Column(

                children: [

                  ////////////////////////////////////////////////////////
                  /// APP LOGO
                  ////////////////////////////////////////////////////////

                  const Icon(
                    Icons.health_and_safety,
                    size: 90,
                    color: Colors.white,
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "CompanionCue",
                    style: GoogleFonts.poppins(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    "Caregiver Portal",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),

                  const SizedBox(height: 40),

                  ////////////////////////////////////////////////////////
                  /// LOGIN CARD
                  ////////////////////////////////////////////////////////

                  Container(

                    padding: const EdgeInsets.all(26),

                    decoration: BoxDecoration(

                      color: Colors.white.withOpacity(0.95),

                      borderRadius: BorderRadius.circular(24),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0,10),
                        )
                      ],
                    ),

                    child: Column(

                      children: [

                        Text(
                          "Login to Continue",
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 25),

                        ////////////////////////////////////////////////////
                        /// EMAIL
                        ////////////////////////////////////////////////////

                        TextField(

                          controller: emailController,

                          decoration: InputDecoration(

                            labelText: "Email",

                            prefixIcon: const Icon(Icons.email),

                            filled: true,
                            fillColor: Colors.grey.shade100,

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),

                          ),
                        ),

                        const SizedBox(height: 16),

                        ////////////////////////////////////////////////////
                        /// PASSWORD
                        ////////////////////////////////////////////////////

                        TextField(

                          controller: passwordController,

                          obscureText: true,

                          decoration: InputDecoration(

                            labelText: "Password",

                            prefixIcon: const Icon(Icons.lock),

                            filled: true,
                            fillColor: Colors.grey.shade100,

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),

                          ),
                        ),

                        const SizedBox(height: 26),

                        ////////////////////////////////////////////////////
                        /// LOGIN BUTTON
                        ////////////////////////////////////////////////////

                        SizedBox(

                          width: double.infinity,
                          height: 50,

                          child: ElevatedButton(

                            onPressed: isLoading ? null : login,

                            style: ElevatedButton.styleFrom(

                              backgroundColor: Colors.teal,

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),

                              elevation: 6,

                            ),

                            child: isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text(
                                    "LOGIN",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        ////////////////////////////////////////////////////
                        /// FOOTER
                        ////////////////////////////////////////////////////

                        Text(
                          "Secure caregiver access",
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        )

                      ],
                    ),
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// DASHBOARD
////////////////////////////////////////////////////////////

class DashboardScreen extends StatefulWidget {
const DashboardScreen({super.key});

@override
State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

@override
void initState() {
super.initState();
setupFCM();
}

void setupFCM() async {


FirebaseMessaging messaging = FirebaseMessaging.instance;

await messaging.requestPermission();

String? token = await messaging.getToken();

if (token != null) {
  await FirebaseDatabase.instance.ref("caregiver_token").set(token);
}

}

////////////////////////////////////////////////////////////
/// DASHBOARD CARD
////////////////////////////////////////////////////////////

Widget dashboardCard(
IconData icon,
String title,
Color color,
VoidCallback onTap
) {


return GestureDetector(

  onTap: onTap,

  child: Container(

    decoration: BoxDecoration(

      gradient: LinearGradient(
        colors: [
          Colors.white,
          color.withOpacity(0.05),
        ],
      ),

      borderRadius: BorderRadius.circular(20),

      boxShadow: [
        BoxShadow(
          color: color.withOpacity(0.15),
          blurRadius: 12,
          offset: const Offset(0,6),
        )
      ],
    ),

    padding: const EdgeInsets.all(20),

    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon,size:32,color:color),
        ),

        const SizedBox(height:14),

        Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        )

      ],
    ),
  ),
)
    .animate()
    .fadeIn(duration: 500.ms)
    .slideY(begin: 0.3);


}

////////////////////////////////////////////////////////////
/// DASHBOARD UI
////////////////////////////////////////////////////////////

@override
Widget build(BuildContext context) {


return Scaffold(

  body: Stack(

    children: [

      SafeArea(

        child: SingleChildScrollView(

          child: Column(

            children: [


////////////////////////////////////////////////////////////
/// HEADER
////////////////////////////////////////////////////////////


              Container(

                width: double.infinity,
                padding: const EdgeInsets.all(24),

                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xff009688),
                      Color(0xff4db6ac)
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    const Text(
                      "CompanionCue",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height:6),

                    const Text(
                      "Caregiver Dashboard",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height:20),

                    Row(
                      children: [

                        SizedBox(
                          height: 60,
                          width: 60,
                          child: Lottie.asset(
                            "assets/animations/heartbeat.json",
                            repeat: true,
                          ),
                        ),

                        const SizedBox(width:10),

                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            const Text(
                              "Elderly Status",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize:16,
                              ),
                            ),

                            const SizedBox(height:4),

                            Row(
                              children: [

                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                  ),
                                )
                                    .animate(onPlay: (c)=>c.repeat())
                                    .scaleXY(begin:1,end:1.4,duration:900.ms),

                                const SizedBox(width:8),

                                const Text(
                                  "Stable",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )

                              ],
                            )
                          ],
                        )
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height:20),

////////////////////////////////////////////////////////////
/// DASHBOARD GRID
////////////////////////////////////////////////////////////


              Padding(

                padding: const EdgeInsets.symmetric(horizontal:16),

                child: GridView.count(

                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),

                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,

                  children: [

                    dashboardCard(
                        Icons.chat,
                        "Live Chat",
                        Colors.teal,
                            () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ChatScreen()),
                          );
                        }),

                    dashboardCard(
                        Icons.warning,
                        "Emergency Alerts",
                        Colors.red,
                            () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AlertScreen()),
                          );
                        }),

                    dashboardCard(
                      Icons.medication,
                      "Medication",
                      Colors.blue,
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MedicationScreen(),
                          ),
                        );
                      }),

                    dashboardCard(
                        Icons.memory,
                        "Device Status",
                        Colors.orange,
                            () {}),

                  ],
                ),
              ),

              const SizedBox(height:120),
            ],
          ),
        ),
      ),


////////////////////////////////////////////////////////////
/// AI ASSISTANT (FLOATING + MOVING)
////////////////////////////////////////////////////////////

      Positioned(

        bottom: 20,
        right: 10,

        child: GestureDetector(

          onTap: () {

            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const ChatScreen()),
            );

          },

          child: SizedBox(
            height: 120,
            child: Lottie.asset(
              "assets/animations/assistant.json",
              repeat: true,
            ),)
                .animate(onPlay: (controller) => controller.repeat())
                .moveY(begin: 0, end: -15, duration: 2.seconds)
                .then()
                .moveY(begin: -15, end: 0, duration: 2.seconds),
          

        ),

      )

    ],
  ),
);

}
}


////////////////////////////////////////////////////////////
/// MEDICINE TIMER 
////////////////////////////////////////////////////////////
class MedicationScreen extends StatefulWidget {
  const MedicationScreen({super.key});

  @override
  State<MedicationScreen> createState() => _MedicationScreenState();
}

class _MedicationScreenState extends State<MedicationScreen> {

  TimeOfDay? morning;
  TimeOfDay? afternoon;
  TimeOfDay? night;

  final dbRef = FirebaseDatabase.instance.ref("medication_times");

  Future<void> pickTime(int slot) async {

    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        if (slot == 1) morning = picked;
        if (slot == 2) afternoon = picked;
        if (slot == 3) night = picked;
      });
    }
  }

  String formatTime(TimeOfDay? time) {
    if (time == null) return "Select Time";
    final hour = time.hour.toString().padLeft(2,'0');
    final minute = time.minute.toString().padLeft(2,'0');
    return "$hour:$minute";
  }

  void saveTimes() {

    dbRef.set({
      "morning": formatTime(morning),
      "afternoon": formatTime(afternoon),
      "night": formatTime(night),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Medication schedule saved")),
    );
  }

////////////////////////////////////////////////////////////
/// MEDICATION CARD
////////////////////////////////////////////////////////////

  Widget medCard(
      String title,
      String subtitle,
      IconData icon,
      Color color,
      TimeOfDay? time,
      int slot
      ) {

    return Container(

      margin: const EdgeInsets.only(bottom:16),

      decoration: BoxDecoration(

        gradient: LinearGradient(
          colors: [
            Colors.white,
            color.withOpacity(0.05)
          ],
        ),

        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0,6),
          )
        ],
      ),

      child: ListTile(

        contentPadding: const EdgeInsets.all(18),

        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon,color:color,size:28),
        ),

        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize:16,
          ),
        ),

        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize:13,
            color: Colors.grey,
          ),
        ),

        trailing: ElevatedButton.icon(

          onPressed: () => pickTime(slot),

          icon: const Icon(Icons.access_time),

          label: Text(formatTime(time)),

          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

////////////////////////////////////////////////////////////
/// UI
////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Column(

        children: [

////////////////////////////////////////////////////////////
/// HEADER
////////////////////////////////////////////////////////////

          Container(

            width: double.infinity,

            padding: const EdgeInsets.only(
                top:60,left:20,right:20,bottom:30),

            decoration: const BoxDecoration(

              gradient: LinearGradient(
                colors: [
                  Color(0xff009688),
                  Color(0xff4db6ac)
                ],
              ),

              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),

            child: Row(

              children: [

                const Icon(
                  Icons.medication,
                  color: Colors.white,
                  size: 34,
                ),

                const SizedBox(width:10),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      "Medication Schedule",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize:22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Text(
                      "Set reminder times",
                      style: TextStyle(
                        color: Colors.white70,
                      ),
                    )
                  ],
                )
              ],
            ),
          ),

////////////////////////////////////////////////////////////
/// MEDICATION SLOTS
////////////////////////////////////////////////////////////

          Expanded(

            child: Padding(

              padding: const EdgeInsets.all(16),

              child: Column(

                children: [

                  medCard(
                    "Morning Medicine",
                    "First dose of the day",
                    Icons.wb_sunny,
                    Colors.orange,
                    morning,
                    1,
                  ),

                  medCard(
                    "Afternoon Medicine",
                    "Midday medication",
                    Icons.wb_cloudy,
                    Colors.blue,
                    afternoon,
                    2,
                  ),

                  medCard(
                    "Night Medicine",
                    "Before sleep dose",
                    Icons.nightlight_round,
                    Colors.indigo,
                    night,
                    3,
                  ),

                  const Spacer(),

////////////////////////////////////////////////////////////
/// SAVE BUTTON
////////////////////////////////////////////////////////////

                  SizedBox(

                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton(

                      onPressed: saveTimes,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 6,
                      ),

                      child: const Text(
                        "SAVE MEDICATION TIMES",
                        style: TextStyle(
                          fontSize:16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )

                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// CHAT SCREEN
////////////////////////////////////////////////////////////

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final dbRef = FirebaseDatabase.instance.ref("chats");

    return Scaffold(

      appBar: AppBar(title: const Text("Live Chat")),

      body: StreamBuilder(

        stream: dbRef.onValue,

        builder: (context, snapshot) {

          if (!snapshot.hasData ||
              snapshot.data!.snapshot.value == null) {
            return const Center(child: Text("No messages"));
          }

          final data =
          Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);

          final messages = data.values.toList();

          return ListView.builder(

            itemCount: messages.length,

            itemBuilder: (context, index) {

              final message =
              Map<String, dynamic>.from(messages[index]);

              return Container(

                margin: const EdgeInsets.symmetric(
                    vertical: 6, horizontal: 12),

                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  color: Colors.teal[50],
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(message["text"] ?? ""),

                    const SizedBox(height:4),

                    Text(
                      "Sender: ${message["sender"] ?? ""}",
                      style: const TextStyle(
                          fontSize:12,
                          color: Colors.grey),
                    )

                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// ALERT SCREEN
////////////////////////////////////////////////////////////

class AlertScreen extends StatefulWidget {
  const AlertScreen({super.key});

  @override
  State<AlertScreen> createState() => _AlertScreenState();
}

class _AlertScreenState extends State<AlertScreen> {

  final dbRef = FirebaseDatabase.instance.ref("alerts");
  final AudioPlayer _player = AudioPlayer();

  String? lastAlertId;

  void showEmergencyPopup(String message) async {

    await _player.play(AssetSource('alarm.mp3'));

    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 2000);
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(

        backgroundColor: Colors.red[50],

        title: const Text(
          "🚨 EMERGENCY ALERT",
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            //////////////////////////////////////////////////////
            /// ALARM ANIMATION
            //////////////////////////////////////////////////////

            SizedBox(
              height: 120,
              child: Lottie.asset(
                "assets/animations/alarm.json",
                repeat: true,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),

          ],
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("ACKNOWLEDGE"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Emergency Alerts")),

      body: StreamBuilder(
        stream: dbRef.onValue,
        builder: (context, snapshot) {

          if (!snapshot.hasData ||
              snapshot.data!.snapshot.value == null) {
            return const Center(child: Text("No alerts found"));
          }

          final data =
          Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);

          final alerts = data.entries.toList();

          for (var entry in alerts) {

            final alertId = entry.key;
            final alert =
            Map<String, dynamic>.from(entry.value);

            if (alert["status"] == "critical" &&
                alertId != lastAlertId) {

              lastAlertId = alertId;

              WidgetsBinding.instance.addPostFrameCallback((_) {
                showEmergencyPopup(alert["message"]);
              });
            }
          }

          return ListView.builder(
            itemCount: alerts.length,
            itemBuilder: (context, index) {

              final alert =
              Map<String, dynamic>.from(alerts[index].value);

              return Card(
                color: Colors.red[100],
                child: ListTile(
                  leading: const Icon(Icons.warning,color: Colors.red),
                  title: Text(alert["message"] ?? ""),
                  subtitle: Text("Time: ${alert["time"] ?? ""}"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}