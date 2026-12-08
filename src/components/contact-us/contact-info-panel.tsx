import {
  Globe,
  Mail,
  MapPin,
  MessageCircle,
  Phone,
  type LucideIcon,
} from "lucide-react";

type InfoRowProps = {
  icon: LucideIcon;
  text: string;
  href?: string;
};

function InfoRow({ icon: Icon, text, href }: InfoRowProps) {
  return (
    <div className="flex items-start gap-2.5 text-sm leading-relaxed text-brand-deep-foreground">
      <Icon aria-hidden className="mt-0.5 size-5 shrink-0" />
      {href ? (
        <a href={href} className="break-all hover:underline">
          {text}
        </a>
      ) : (
        <span>{text}</span>
      )}
    </div>
  );
}

export function ContactInfoPanel() {
  return (
    <aside className="rounded-3xl bg-linear-to-br from-brand-deep to-primary p-6 text-brand-deep-foreground sm:p-8 lg:w-95 lg:shrink-0">
      <h2 className="text-xl font-bold">Contact Information</h2>
      <p className="mt-1 text-sm leading-relaxed text-brand-deep-muted">
        Get in touch with us to get the best service
      </p>

      <div className="mt-8 flex flex-col gap-4">
        <InfoRow
          icon={Phone}
          text="+61426 939 026"
          href="tel:+61426939026"
        />
        <InfoRow
          icon={Mail}
          text="contact@taskoraservices.com.au"
          href="mailto:contact@taskoraservices.com.au"
        />
      </div>

      <div className="mt-8">
        <p className="text-sm font-semibold">
          Location <span className="text-destructive">*</span>
        </p>
        <div className="mt-2">
          <InfoRow icon={MapPin} text="Australia" />
        </div>
      </div>

      <div className="mt-8">
        <p className="text-sm font-semibold">
          Chat with us <span className="text-destructive">*</span>
        </p>
        <p className="mt-1 text-sm leading-relaxed text-brand-deep-muted">
          Speak to our friendly team 24/7
        </p>
        <div className="mt-4 flex items-center gap-4">
          <Globe aria-hidden className="size-6" />
          <Mail aria-hidden className="size-6" />
          <MessageCircle aria-hidden className="size-6" />
        </div>
      </div>
    </aside>
  );
}
