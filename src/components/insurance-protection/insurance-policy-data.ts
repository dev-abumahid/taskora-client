import type { PolicySectionData } from "@/components/shared/policy-section";

export const INSURANCE_EFFECTIVE_DATE = "01/08/2026";

export const INSURANCE_SECTIONS: PolicySectionData[] = [
  {
    title: "1. Purpose",
    blocks: [
      "Taskora is an online marketplace that connects Service Seekers with independent Service Providers.",
      "Taskora may maintain a Third-Party Liability Insurance Policy to provide eligible coverage for approved claims arising from services booked and paid for through the Taskora platform.",
      "This insurance is intended to provide an additional level of protection for eligible users. It is not a substitute for a Service Provider maintaining their own insurance where required by law or industry standards.",
      "Coverage is always subject to the insurer's terms, conditions, exclusions, deductibles, and policy limits.",
    ],
  },
  {
    title: "2. Who Is Covered?",
    blocks: [
      {
        heading: "Subject to eligibility requirements, the policy may cover:",
        items: [
          "Registered Service Providers",
          "Eligible Service Seekers (for covered incidents)",
          "Taskora (where applicable under the policy)",
        ],
      },
      "Coverage applies only to eligible bookings made through Taskora.",
    ],
  },
  {
    title: "3. What Is Covered?",
    blocks: [
      "The policy may cover legal liability arising from:",
      { subheading: "Personal Injury" },
      {
        heading:
          "Accidental bodily injury to another person occurring during an eligible Taskora booking. Examples:",
        items: [
          "Customer trips over equipment left by the provider.",
          "Painter accidentally injures another person while working.",
        ],
      },
      { subheading: "Property Damage" },
      {
        heading: "Accidental damage to third-party property. Examples:",
        items: [
          "Broken window",
          "Damaged flooring",
          "Broken furniture",
          "Damaged appliances",
        ],
      },
      { subheading: "Legal Defence Costs" },
      "Reasonable legal defence costs approved by the insurer.",
      { subheading: "Compensation" },
      "Court-awarded compensation or approved settlements arising from covered incidents.",
    ],
  },
  {
    title: "4. Recommended Coverage Limit",
    blocks: [
      {
        heading: "A typical starting point for Australian marketplaces is:",
        items: [
          "Public Liability: AUD $20 million per occurrence.",
          "Professional Indemnity (where applicable): AUD $5–10 million.",
          "Cyber Liability Insurance: AUD $5 million or more, depending on the platform's size and risk profile.",
        ],
      },
      "The appropriate limits depend on Taskora's services, transaction volume, and insurer advice.",
    ],
  },
  {
    title: "5. Eligibility Requirements",
    blocks: [
      {
        heading: "Coverage generally applies only if:",
        items: [
          "The booking was made through Taskora.",
          "Payment was processed through Taskora.",
          "Both parties have verified Taskora accounts.",
          "The service was legal and permitted under Taskora's Terms.",
          "The incident occurred during the booked service period.",
          "The provider complied with applicable laws and safety requirements.",
        ],
      },
    ],
  },
  {
    title: "6. Exclusions",
    blocks: [
      {
        heading: "The policy would typically not cover:",
        items: [
          "Intentional or criminal acts.",
          "Fraud or dishonest conduct.",
          "Poor workmanship or failure to complete a job.",
          "Normal wear and tear.",
          "Contractual disputes.",
          "Defamation.",
          "Intellectual property disputes.",
          "Professional negligence (unless covered by a Professional Indemnity policy).",
          "Vehicle accidents (covered by motor vehicle insurance).",
          "Injuries to the Service Provider themselves (workers' compensation or personal accident insurance may apply instead).",
          "Cash, jewellery, securities, or other high-value items.",
          "Illegal activities.",
          "Acts of war or terrorism.",
          "Pollution (unless specifically included).",
          "Known defects existing before the service.",
        ],
      },
    ],
  },
  {
    title: "7. Service Provider Insurance Requirements",
    blocks: [
      {
        heading:
          "Certain categories of providers may be required to maintain their own insurance before accepting jobs, including but not limited to:",
        items: [
          "Electricians",
          "Plumbers",
          "Builders",
          "Carpenters",
          "Roofers",
          "Removalists",
          "Arborists",
          "Cleaners (commercial)",
          "Pest controllers",
          "Security service providers",
        ],
      },
      "Taskora may request proof of current insurance at any time.",
    ],
  },
  {
    title: "8. Claims Process",
    blocks: [
      {
        heading: "To make a claim, the affected party should:",
        ordered: true,
        items: [
          "Notify Taskora as soon as reasonably possible after the incident.",
          "Submit a claim through the Taskora platform.",
          {
            text: "Provide:",
            items: [
              "Booking ID",
              "Date and time of the incident",
              "Description of the event",
              "Photographs (if applicable)",
              "Witness details (if available)",
              "Police report (where relevant)",
              "Quotes or invoices for repairs or losses",
            ],
          },
          "Cooperate with Taskora and the insurer during the investigation.",
        ],
      },
    ],
  },
  {
    title: "9. Investigation",
    blocks: [
      {
        heading: "Taskora and/or its insurer may:",
        items: [
          "Request additional information.",
          "Inspect damaged property.",
          "Interview the parties involved.",
          "Obtain expert reports.",
          "Accept or deny the claim based on the policy terms.",
        ],
      },
    ],
  },
  {
    title: "10. No Guarantee of Coverage",
    blocks: [
      "Submitting a claim does not guarantee payment.",
      "All claims are assessed solely by the insurer in accordance with the insurance policy.",
    ],
  },
  {
    title: "11. Independent Contractors",
    blocks: [
      "Service Providers are independent contractors and are not employees, agents, or representatives of Taskora.",
      "Except where required by law or expressly covered by insurance, Service Providers are responsible for maintaining any licences, registrations, permits, and insurance required for the services they provide.",
    ],
  },
  {
    title: "12. Policy Changes",
    blocks: [
      "Taskora may amend, replace, suspend, or discontinue this insurance program at any time. Any changes will not affect claims arising from incidents that occurred while the relevant policy was in force, subject to the insurer's terms.",
    ],
  },
];
