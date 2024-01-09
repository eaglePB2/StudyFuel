import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";
import "package:merchantfuel/api/get_partner.dart";
import "package:merchantfuel/graphs/bar_chart.dart";
import "package:merchantfuel/graphs/pie_chart.dart";
import "package:merchantfuel/theme/colors.dart";
import "package:merchantfuel/graphs/line_chart.dart";

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  //navigation
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey[300],
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey[900],
        elevation: 0,
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Merchant',
                style:
                    GoogleFonts.bebasNeue(fontSize: 32, color: primaryColorAlt),
              ),
              TextSpan(
                text: 'Fuel',
                style: GoogleFonts.bebasNeue(fontSize: 32, color: primaryColor),
              ),
            ],
          ),
        ),
        actions: [
          // cart button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // Sign out the user
              try {
                await FirebaseAuth.instance.signOut();
                // Navigate to the cart page after successful logout
                if (!context.mounted) return;
                Navigator.pushNamed(context, '/authpage');
              } catch (e) {
                print("Error logging out: $e");
                // Handle error, if any
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: PartnerApi.getPartnerData('partner/show'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('User data not found'),
            );
          }

          final userData = snapshot.data!;
          String name = userData["data"]["partner_name"];

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // banner
              Container(
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                margin: const EdgeInsets.symmetric(horizontal: 25),
                padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // message
                        Text('Welcome back, $name!',
                            style: GoogleFonts.bebasNeue(fontSize: 20)),
                        Text('Your current earnings: RM XX.XX',
                            style: GoogleFonts.bebasNeue(fontSize: 15)),
                      ],
                    ),
                  ],
                ),
              ),
      
              const SizedBox(height: 20),
      
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 25),
                  width: double.infinity,
                  height: 300,
                  decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                  child: const LineChartSS(),
                ),
              ),
      
              const SizedBox(height: 20),
      
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 25),
                  width: double.infinity,
                  height: 300,
                  decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                  child: const PieChartSS(),
                ),
              ),
      
              const SizedBox(height: 20),
      
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 25),
                  width: double.infinity,
                  height: 300,
                  decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                  child: const BarChartSS(),
                ),
              ),
            ],
          ),
        );
        }
      ),
    );
  }
}
