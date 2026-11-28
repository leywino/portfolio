import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/model/social_media.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

import '../../model/route_model.dart';

final List<RouteModel> ksMenu = [
  const RouteModel(label: 'Home', route: Routes.home),
  const RouteModel(label: 'Projects', route: Routes.projectsView),
  const RouteModel(label: 'About', route: Routes.aboutView),
  const RouteModel(label: 'Experience', route: Routes.experienceView),
  const RouteModel(label: 'Contact', route: Routes.contactView),
];

const String ksHomeBottomSheetTitle = 'Flutter and Android work';
const String ksHomeBottomSheetDescription =
    'I build production Flutter apps and native Android integrations in Kotlin and Java, from custom plugins and offline storage to the interface on top.';
const String ksHiMyNameIs = "Hi, my name is";
const String ksRealName = "Muhammad Arshad";
const String ksNickName = "Leywino";
const String ksIamA = "I am a";
const String ksFlutterDev = "Flutter Developer";
const String ksKnowMore = "Know More";
const String ksHeroIntro =
    "I build production Flutter apps and native Android integrations in Kotlin and Java, from custom plugins and offline storage to the interface on top.";
const String ksFocusLabel = "Focus";
const List<String> ksCapabilities = <String>[
  "Flutter",
  "Kotlin",
  "Android SDK",
  "Plugins",
  "Offline storage",
  "Performance",
];
const String ksHomeWorkTitle = "Recent work";
const String ksHomeWorkIntro =
    "Shipped apps and open-source packages, including WakePoint, AnimeTint and Flutter plugins published on pub.dev.";
const String ksMoreAboutMe = "More about me";
const String ksAboutPullQuote =
    "I cut app start-up time by 20% by lazy-loading work and keeping Bloc state transitions tight.";
const String ksAboutMe = "About Me";
const String ksAboutMeDescription = '''
I'm a Flutter developer focused on Android, with professional experience building production apps and native integrations. At Resolute India I worked across 15+ apps, wrote Kotlin and Java plugins, and led a canvas drawing app built with Bloc and custom painters.

My core stack is Dart, Kotlin and Java, with Bloc, Provider, Hive and Sqflite for state and local storage. I care about clean architecture, debugging device-level problems, and interfaces that feel native.

I'm self-taught, currently studying English at IGNOU, and I publish Flutter plugins and Android utilities on GitHub and pub.dev.''';

const String ksAboutIntro =
    "I'm a Flutter and Android developer based in Kochi. I build production apps end to end, including the native Kotlin and Java code behind the Flutter layer.";
const String ksAboutApproachTitle = "How I build";
const String ksAboutApproachBody =
    "I start with the data and platform constraints: what has to work offline, which device APIs are involved, and where state lives. From there I keep clear boundaries between data, domain and presentation, and use Bloc or Provider deliberately instead of spreading state around.\n\nOn Android that often means writing the native side myself — Kotlin and Java plugins for canvas input, APK installation, installed-app queries or BOOX scribble support — then exposing it to Flutter behind a small API. I profile startup and rebuild hot spots before optimizing; on one production app that cut start-up time by 20%.";
const String ksAboutSkillsTitle = "Core stack";
const List<String> ksAboutSkills = <String>[
  "Flutter & Dart",
  "Android / Kotlin",
  "Java",
  "Python",
  "Git",
];

/// Grouped presentation of [ksAboutSkills]. Everything here is already claimed
/// by the flat list; the grouping only makes the stack easier to scan.
const Map<String, List<String>> ksAboutSkillGroups = <String, List<String>>{
  "Languages": <String>["Dart", "Kotlin", "Java", "Python", "C"],
  "Framework": <String>["Flutter"],
  "Platform & tooling": <String>[
    "Android SDK",
    "Git",
    "VS Code",
    "Android Studio",
  ],
  "Data & state": <String>["Bloc", "Provider", "Hive", "Sqflite", "REST APIs"],
  "Architecture": <String>[
    "Clean Architecture",
    "MVVM",
    "MVC",
    "Domain Driven Design",
  ],
};
const String ksAboutCtaTitle = "Let's build something";
const String ksAboutCtaBody =
    "Take a look at the apps and plugins I've shipped, or reach out to talk about your next Android or Flutter project.";
const String ksGetInTouch = "Get in Touch";

const String ksExperienceTitle = "Experience";
const String ksExperienceNextLabel = "Next";
const String ksExperienceCtaTitle = "See the work behind the timeline";
const String ksExperienceCtaBody =
    "The projects page has the shipped apps and open-source packages. If you would rather talk about building one together, contact is open.";
const String ksExperienceIntro =
    "A timeline of the work, training and open-source projects that shape how I build Flutter and Android software.";

const String ksLoadingExperience = "Loading experience…";
const String ksNoExperience = "No experience entries to show yet.";
const String ksNoExperienceBody =
    "The timeline is being updated. Check back soon, or reach out to talk about recent work.";
const String ksExperienceErrorTitle = "Couldn't load experience";
const String ksExperienceErrorBody =
    "The timeline couldn't be loaded right now. Try again in a moment.";

const String ksGithub = "GitHub";
const String ksLinkedIn = "LinkedIn";
const String ksDiscord = "Discord";
const String ksInstagram = "Instagram";
const String ksSlash = "/";
const String ksVerticalBar = "|";
const String ksViewProjects = "View Projects";
const String ksMadeWith = "Made with Flutter";
const String ksCC = "© 2026 Muhammad Arshad";

const String ksDiscordLink = "https://discordapp.com/users/876696369094598676";
const String ksLinkedInLink = "https://www.linkedin.com/in/muhammadarshadk";
const String ksGithubLink = "https://github.com/leywino";
const String ksInstagramLink = "https://instagram.com/leywino";
const String ksWhatsappLink = "https://wa.me/919778490225";
const String ksStackOverflowLink =
    "https://stackoverflow.com/users/22588542/muhammad-arshad";

final List<SocialMedia> ksSocialMedia = [
  SocialMedia(
    label: ksGithub,
    link: ksGithubLink,
    icon: FaIcon(FontAwesomeIcons.github, color: kInk, size: s18),
  ),
  SocialMedia(
    label: ksLinkedIn,
    link: ksLinkedInLink,
    icon: FaIcon(FontAwesomeIcons.linkedin, color: kInk, size: s18),
  ),
  SocialMedia(
    label: ksDiscord,
    link: ksDiscordLink,
    icon: FaIcon(FontAwesomeIcons.discord, color: kInk, size: s18),
  ),
  SocialMedia(
    label: ksInstagram,
    link: ksInstagramLink,
    icon: FaIcon(FontAwesomeIcons.instagram, color: kInk, size: s18),
  ),
  SocialMedia(
    label: ksWhatsapp,
    link: ksWhatsappLink,
    icon: FaIcon(FontAwesomeIcons.whatsapp, color: kInk, size: s18),
  ),
  SocialMedia(
    label: ksStackOverflow,
    link: ksStackOverflowLink,
    icon: FaIcon(FontAwesomeIcons.stackOverflow, color: kInk, size: s18),
  ),
];

const String ksContactTitle = "Contact";
const String ksContactSupporting =
    "Have a project, a question, or want to talk Flutter and Android? I'm easy to reach.";
const String ksEmailMe = "Email Me";
const String ksCopy = "Copy";
const String ksCopied = "Copied!";
const String ksEmailCopied = "Email copied to clipboard";
const String ksPhoneCopied = "Phone number copied to clipboard";
const String ksCopyFailed = "Couldn't copy — select the text manually.";
const String ksFindMeOnline = "Find me online";
const String ksWhatsapp = "WhatsApp";
const String ksStackOverflow = "Stack Overflow";

const String ksContactInfo = "Contact Info";
const String ksPhone = "+91 9778490225";
const String ksEmail = "mhdarshaddeveloper@gmail.com";
const String ksInspiredFrom = "Inspired from";
const String ksYelwinoo = "Ye Lwin Oo";
const String ksYelwinooLink = "https://ye-lwin-oo.vercel.app/";
const String ksDavid = "David Cobbina";
const String ksDavidLink = "https://davidcobbina.com/";

const String ksWorkingTogether = "Interested in working together?";
const String ksOpenToWork = "I'm open to Flutter and Android roles.";

const String ksProjects = "Projects";
const String ksView = "View";
const String ksFeaturedProjects = "Featured Projects";
const String ksSelectedWork = "SELECTED WORK";
const String ksAllProjects = "All";
// Names only projects that exist in assets/data/projects.json: the previous
// copy listed Groovy and TorrentSearch, which the grid never showed.
const String ksProjectsIntro =
    "Shipped apps, open-source plugins and Android utilities, including WakePoint, AnimeTint and Almanac. Open a card for the full case study.";
const String ksNoProjects = "No projects to show yet.";
const String ksNoProjectsBody =
    "New case studies are on the way. In the meantime, reach out to talk about recent work.";
const String ksNoFilteredProjects = "No projects in this category";
const String ksNoFilteredProjectsBody =
    "Try another category, or show the full list.";
const String ksProjectsErrorTitle = "Couldn't load projects";
const String ksProjectsErrorBody =
    "The case studies couldn't be loaded right now. Try again in a moment.";

/// Used when the failure was not a content problem (for example an unexpected
/// programming error). Kept distinct so the copy never implies the JSON file is
/// at fault when it may not be.
const String ksProjectsErrorFallbackBody =
    "Something went wrong while loading the case studies. Try again.";
const String ksLoadingProjects = "Loading case studies…";
const String ksRetry = "Try again";
const String ksLiveDemo = "Live Demo";
const String ksViewOnGithub = "View on GitHub";
const String ksPlayStore = "Play Store";
const String ksCaseStudy = "View case study";
const String ksUntitledProject = "Untitled project";
const String ksPreviewUnavailable = "Preview unavailable";
const String ksOverview = "Overview";
const String ksTechStack = "Stack";
const String ksPlatformLabel = "Platform";
const String ksCategoryLabel = "Category";
const String ksDesignerLabel = "Design";
const String ksScreens = "Screens";
const String ksPreviousScreenshot = "Previous screenshot";
const String ksNextScreenshot = "Next screenshot";
const String ksNoDescription =
    "A detailed write-up for this project is coming soon.";
const String ksClose = "Close";
const String ksBackHome = "Back to home";
const String ksBackToTop = "Back to top";
const String ksProjectCountSuffix = "PROJECTS";
