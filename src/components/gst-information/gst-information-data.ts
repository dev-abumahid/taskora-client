import type { PolicySectionData } from "@/components/shared/policy-section";

export const GST_SECTIONS: PolicySectionData[] = [
  {
    title: "GST for Service Providers",
    blocks: [
      "If your annual GST turnover is $75,000 or more, you are required to register for GST with the Australian Taxation Office (ATO). This threshold applies to your total business income, including earnings through Taskora and any other sources.",
      "Once registered for GST, you must include GST in the price of your services and lodge regular Business Activity Statements (BAS) with the ATO.",
      "If your turnover is below $75,000, GST registration is optional. However, you may still choose to register voluntarily.",
    ],
  },
  {
    title: "When GST Applies to Tasks",
    blocks: [
      "GST applies to a task when the service provider is registered for GST. In this case, the bid amount must be GST-inclusive.",
      "Taskora service fees charged to providers are also subject to GST. A tax invoice for Taskora's service fee is provided automatically for each completed task.",
    ],
  },
  {
    title: "All bids must be GST-inclusive",
    blocks: [
      "If you are registered for GST, your bid price must include GST. This ensures transparency for task posters and compliance with Australian Consumer Law. Do not add GST on top of your quoted price after a bid is accepted.",
    ],
  },
  {
    title: "Invoices and Tax Responsibilities",
    blocks: [
      "Taskora generates a tax invoice for every completed task. These invoices include your ABN (if provided), the task amount, GST component (where applicable), and Taskora's service fee.",
      "You can download invoices from your task dashboard. We recommend keeping records of all invoices for your BAS lodgement.",
    ],
  },
];
