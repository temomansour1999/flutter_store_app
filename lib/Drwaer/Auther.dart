import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:store2/home.dart';
import 'package:url_launcher/url_launcher.dart';
import '../home/Divces.dart';
import '../main.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';


class Auther extends StatelessWidget {
  late final String url;
late final String facebookurl ="https://www.facebook.com/tammam.mansour.100?mibextid=ZbWKwL";
  late final String InstagramUrl ="hhttps://www.instagram.com/tammam_manosour?igsh=MXRmYThsZHd1MnM2Yw==";
  late final String Xurl ="https://x.com/tammam12mansour?t=Wo1YazImyQSN0iUui7Vjtg&s=09";

  late final String Github ="https://github.com/temomansour1999";
  late final String LinkedIn ="https://www.linkedin.com/in/tammam-mansour-842233294?utm_source=share&utm_campaign=share_via&utm_content=profile&utm_medium=android_app";
  late final String Cvurl ="https://drive.google.com/file/d/1KUGedYfMurAiqTTO8K2Ta8IjgqvHAWJu/view?usp=drive_link";

  Auther({required this.url});

  // This method handles the launch
  void _launchUrl() async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // Optional: handle error
      debugPrint("Could not launch $url");
    }
  }
  void _launchFacebookUrl() async {
    final Uri uri = Uri.parse(facebookurl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // Optional: handle error
      debugPrint("Could not launch $facebookurl");
    }
  }
  void _launchInstagramUrl() async {
    final Uri uri = Uri.parse(InstagramUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // Optional: handle error
      debugPrint("Could not launch $InstagramUrl");
    }
  }
  void _launchXUrl() async {
    final Uri uri = Uri.parse(Xurl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // Optional: handle error
      debugPrint("Could not launch $Xurl");
    }
  }
  void _launchLinkedinUrl() async {
    final Uri uri = Uri.parse(LinkedIn);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // Optional: handle error
      debugPrint("Could not launch $LinkedIn");
    }
  }
  void _launchGitubUrl() async {
    final Uri uri = Uri.parse(Github);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // Optional: handle error
      debugPrint("Could not launch $Github");
    }
  }
  void _launchCvurlUrl() async {
    final Uri uri = Uri.parse(Cvurl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // Optional: handle error
      debugPrint("Could not launch $Cvurl");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
              image: AssetImage("images/Logo.png"), // Your image path
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.3), // Adjust the 0.2 as needed
                BlendMode.dstATop,
              ) // Or BoxFit.fill, BoxFit.contain as needed
              ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Center(child: Image.asset("images/Logo.png",height: 250,width: 250,),),
            Center(
                child: Text(
              "Tammam Mansour",
              style: TextStyle(fontSize: 30, ),
            )),
            Center(child: Text("Software Eng",  style: TextStyle(fontSize: 20, ),)),

            Center(child: Text(textAlign: TextAlign.center,"Hello! I’m Tammam mansour, a Photoshop and Illustrator designer who loves turning ideas into vibrant visuals. Here you’ll find a peek into my creative journey, the skills I’m passionate about, and the projects that inspire me. Let’s connect and make something beautiful together.",

              style: TextStyle(fontSize: 15,),)),
SizedBox(height: 20,),

            Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(45)),
                ),
                child: TextButton(
                  child: Text("Web Site",  style: TextStyle(fontSize: 20, color: Colors.teal),),
                  onPressed: _launchUrl,
                ),
              ),
            ),
            SizedBox(height: 40,),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(45)),
                    ),
                    child:
                    IconButton(
                      icon: FaIcon(FontAwesomeIcons.facebook,color: Colors.teal,),
                      onPressed:_launchFacebookUrl
                    ),

                  ),
                  SizedBox(width: 10,),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(45)),
                    ),
                    child:
                    IconButton(
                        icon: FaIcon(FontAwesomeIcons.instagram,color: Colors.teal,),
                        onPressed:_launchInstagramUrl
                    ),

                  ),
                  SizedBox(width: 10,),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(45)),
                    ),
                    child:
                    IconButton(
                        icon: FaIcon(FontAwesomeIcons.twitter,color: Colors.teal,),
                        onPressed:_launchXUrl
                    ),

                  ),
                  SizedBox(width: 10,),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(45)),
                    ),
                    child:
                    IconButton(
                        icon: FaIcon(FontAwesomeIcons.linkedin,color: Colors.teal,),
                        onPressed:_launchLinkedinUrl
                    ),

                  ),
                  SizedBox(width: 10,),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(45)),
                    ),
                    child:
                    IconButton(
                        icon:FaIcon(FontAwesomeIcons.github,color: Colors.teal,),
                        onPressed:_launchGitubUrl
                    ),

                  ),
                  SizedBox(width: 10,),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(45)),
                    ),
                    child:
                    IconButton(
                        icon:FaIcon(FontAwesomeIcons.link,color: Colors.teal,),
                        onPressed:_launchCvurlUrl
                    ),

                  ),
                ],
              ),
            )
          ],
        ),
      ),
      appBar: AppBar(
        title: Text("About Me",style: TextStyle(color: Colors.white),),
      ),
      floatingActionButton: FloatingActionButton(
        shape: CircleBorder(),
        onPressed: () {
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (context) => MyHomePage()));
        },
        child: Icon(
          Icons.home,
          color: Colors.white70,
        ),
      ),
    );
  }
}
