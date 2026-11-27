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

const String ksHomeBottomSheetTitle = 'Build Great Apps!';
const String ksHomeBottomSheetDescription =
    'Stacked is built to help you build better apps. Give us a chance and we\'ll prove it to you. Check out stacked.filledstacks.com to learn more';
const String ksHiMyNameIs = "Hi, my name is";
const String ksRealName = "Muhammad Arshad";
const String ksNickName = "Leywino";
const String ksIamA = "I am a";
const String ksFlutterDev = "Flutter Developer";
const String ksKnowMore = "Know More";
const String ksHeroIntro =
    "I build fast, reliable Flutter apps for Android and the web, with clean architecture and interface detail that holds up in daily use.";
const String ksFocusLabel = "Focus";
const List<String> ksCapabilities = <String>[
  "Flutter",
  "Dart",
  "Android",
  "Architecture",
  "Performance",
  "Product engineering",
];
const String ksHomeWorkTitle = "Recent work";
const String ksHomeWorkIntro =
    "A small selection of projects that show how I approach product engineering, from the interface down to the data.";
const String ksMoreAboutMe = "More about me";
const String ksAboutPullQuote =
    "Performance is a feature, so I profile before optimizing and keep widget rebuilds intentional.";
const String ksAboutMe = "About Me";
const String ksAboutMeDescription = '''
I’m a Flutter developer with a strong focus on Android, building clean and responsive apps that feel native and smooth. I enjoy crafting functional user experiences with attention to performance and maintainability.

While I can build for other platforms, my primary goal is to deliver high-quality Android apps using patterns like Bloc and a modular architecture for scalability and clarity.

Outside of app development, I explore open-source projects, contribute translations, and keep improving my skills by experimenting with practical, user-first features.''';

const String ksAboutIntro =
    "I'm a Flutter and Android developer focused on building fast, reliable software. I care about clean architecture, thoughtful UX, and code that stays readable as a product grows.";
const String ksAboutApproachTitle = "How I build";
const String ksAboutApproachBody =
    "I build apps around an offline-first, clean architecture mindset: clear boundaries between data, domain and presentation, predictable state, and tests where they matter most. Performance is a feature, so I profile before optimizing and keep widget rebuilds intentional.\n\nAlongside product work I contribute to open-source projects and localization efforts, which keeps me close to the Flutter ecosystem and to the people who use it.";
const String ksAboutSkillsTitle = "Core stack";
const List<String> ksAboutSkills = <String>[
  "Flutter & Dart",
  "Android / Kotlin",
  "Python",
  "Linux / Tooling",
  "Git & CI",
];

/// Grouped presentation of [ksAboutSkills]. Everything here is already claimed
/// by the flat list; the grouping only makes the stack easier to scan.
const Map<String, List<String>> ksAboutSkillGroups = <String, List<String>>{
  "Languages": <String>["Dart", "Kotlin", "Python"],
  "Framework": <String>["Flutter"],
  "Platform & tooling": <String>["Android", "Linux", "Git & CI"],
};
const String ksAboutCtaTitle = "Let's build something";
const String ksAboutCtaBody =
    "Take a look at the work I've shipped, or reach out to talk about your next app.";
const String ksGetInTouch = "Get in Touch";

const String ksExperienceTitle = "Experience";
const String ksExperienceNextLabel = "Next";
const String ksExperienceCtaTitle = "See the work behind the timeline";
const String ksExperienceCtaBody =
    "The projects page has the shipped apps and case studies. If you would rather talk about building one together, contact is open for freelance work.";
const String ksExperienceIntro =
    "A timeline of the work, study and community contributions that shape how I build software today.";

const String ksExperienceRoleFlutter = "Flutter & Android Developer";
const String ksExperienceOrgFlutter = "Freelance & product work";
const String ksExperiencePeriodFlutter = "Present";
const String ksExperienceSummaryFlutter =
    "Building responsive Flutter apps for Android and web, from first prototype to release. I work closely with the product side to turn rough ideas into maintainable features.";
const List<String> ksExperienceHighlightsFlutter = <String>[
  "Ship Flutter apps for Android and web from a single, maintainable codebase.",
  "Model offline-first data flows with clear data, domain and presentation boundaries.",
  "Profile rendering and startup paths before optimizing the hot spots.",
];
const List<String> ksExperienceTagsFlutter = <String>[
  "Flutter",
  "Dart",
  "Android",
  "Kotlin",
  "Clean Architecture",
];

const String ksExperienceRoleEducation = "Software Engineering Foundations";
const String ksExperienceOrgEducation = "Coursework & self-directed study";
const String ksExperiencePeriodEducation = "Ongoing";
const String ksExperienceSummaryEducation =
    "A continuous study of the fundamentals behind the frameworks: how languages, data structures and architecture decisions affect the software people actually use.";
const List<String> ksExperienceHighlightsEducation = <String>[
  "Dart, Kotlin and Python fundamentals, data structures and algorithms.",
  "Practical study of app architecture, testing and release workflows.",
];
const List<String> ksExperienceTagsEducation = <String>[
  "Computer Science",
  "Algorithms",
  "Testing",
];

const String ksExperienceRoleCommunity =
    "Open-Source & Localization Contributor";
const String ksExperienceOrgCommunity = "Flutter community";
const String ksExperiencePeriodCommunity = "Ongoing";
const String ksExperienceSummaryCommunity =
    "Contributing beyond my own projects keeps me close to the ecosystem and to the people using it, from translations to small fixes and shared tooling notes.";
const List<String> ksExperienceHighlightsCommunity = <String>[
  "Contribute translations and localization updates for Flutter projects.",
  "Report issues, review small fixes and share tooling notes with other developers.",
];
const List<String> ksExperienceTagsCommunity = <String>[
  "Open Source",
  "Localization",
  "Git",
  "Community",
];

const String ksGithub = "Github";
const String ksLinkedIn = "LinkedIn";
const String ksDiscord = "Discord";
const String ksSlash = "/";
const String ksVerticalBar = "|";
const String ksViewProjects = "View Projects";
const String ksMadeWith = "Made with Flutter";
const String ksCC = "© 2025 Muhammad Arshad";

const String ksDiscordLink = "https://discordapp.com/users/876696369094598676";
const String ksLinkedInLink = "https://www.linkedin.com/in/muhammadarshadk";
const String ksGithubLink = "https://github.com/leywino";
const String ksWhatsappLink = "https://wa.me/919778490225";
const String ksStackOverflowLink =
    "https://stackoverflow.com/users/22588542/muhammad-arshad";

final List<SocialMedia> ksSocialMedia = [
  SocialMedia(
    label: ksGithub,
    link: ksGithubLink,
    icon: FaIcon(
      FontAwesomeIcons.github,
      color: kInk,
      size: s18,
    ),
  ),
  SocialMedia(
    label: ksLinkedIn,
    link: ksLinkedInLink,
    icon: FaIcon(
      FontAwesomeIcons.linkedin,
      color: kInk,
      size: s18,
    ),
  ),
  SocialMedia(
    label: ksDiscord,
    link: ksDiscordLink,
    icon: FaIcon(
      FontAwesomeIcons.discord,
      color: kInk,
      size: s18,
    ),
  ),
  SocialMedia(
    label: ksWhatsapp,
    link: ksWhatsappLink,
    icon: FaIcon(
      FontAwesomeIcons.whatsapp,
      color: kInk,
      size: s18,
    ),
  ),
  SocialMedia(
    label: ksStackOverflow,
    link: ksStackOverflowLink,
    icon: FaIcon(
      FontAwesomeIcons.stackOverflow,
      color: kInk,
      size: s18,
    ),
  ),
];

const String ksContactTitle = "Contact";
const String ksContactSupporting =
    "Have a project, a question, or just want to compare notes on Flutter? I'm easy to reach.";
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
const String ksOpenToWork = "I'm open to freelance.";

const ksProjects = "Projects";
const ksView = "View";
const String ksFeaturedProjects = "Featured Projects";
const String ksSelectedWork = "SELECTED WORK";
const String ksAllProjects = "All";
const String ksProjectsIntro =
    "A selection of shipped apps, open-source work and experiments. Open a card for the full case study.";
const String ksNoProjects = "No projects to show yet.";
const String ksNoProjectsBody =
    "New case studies are on the way. In the meantime, reach out to talk about recent work.";
const String ksNoFilteredProjects = "No projects in this category";
const String ksNoFilteredProjectsBody =
    "Try another category, or show the full list.";
const String ksProjectsErrorTitle = "Couldn't load projects";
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
