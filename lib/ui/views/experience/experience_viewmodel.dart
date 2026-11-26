import 'package:personal_portfolio/model/experience_model.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
import 'package:stacked/stacked.dart';

class ExperienceViewModel extends BaseViewModel {
  final List<ExperienceEntry> _experiences = const <ExperienceEntry>[
    ExperienceEntry(
      role: ksExperienceRoleFlutter,
      organization: ksExperienceOrgFlutter,
      period: ksExperiencePeriodFlutter,
      summary: ksExperienceSummaryFlutter,
      highlights: ksExperienceHighlightsFlutter,
      tags: ksExperienceTagsFlutter,
    ),
    ExperienceEntry(
      role: ksExperienceRoleEducation,
      organization: ksExperienceOrgEducation,
      period: ksExperiencePeriodEducation,
      summary: ksExperienceSummaryEducation,
      highlights: ksExperienceHighlightsEducation,
      tags: ksExperienceTagsEducation,
    ),
    ExperienceEntry(
      role: ksExperienceRoleCommunity,
      organization: ksExperienceOrgCommunity,
      period: ksExperiencePeriodCommunity,
      summary: ksExperienceSummaryCommunity,
      highlights: ksExperienceHighlightsCommunity,
      tags: ksExperienceTagsCommunity,
    ),
  ];

  List<ExperienceEntry> get experiences => _experiences;
}
