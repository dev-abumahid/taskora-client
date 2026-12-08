import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_professional_details/post_professional_details_request.dart';

class PatchProfessionalDetailsRequest extends PostProfessionalDetailsRequest {
  PatchProfessionalDetailsRequest({
    super.categoryIds,
    super.skillIds,
    super.ratePerHourWeekday,
    super.ratePerHourWeekend,
    super.ratePerHourHoliday,
    super.subscriptionRate1Month,
    super.subscriptionRate3Months,
    super.subscriptionRate6Months,
    super.education,
    super.yearsOfExperience,
    super.bio,
    super.attachments,
  });
}
