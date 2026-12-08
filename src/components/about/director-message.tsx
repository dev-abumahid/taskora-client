import { Quote } from "lucide-react";

/** "A Message from Our Director", photo beside the note. */
export function DirectorMessage() {
  return (
    <section className="px-4 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <figure className="mx-auto grid max-w-300 overflow-hidden rounded-3xl bg-accent/60 md:grid-cols-[42fr_58fr] md:rounded-4xl">
        <img
          src="/images/about/director.webp"
          alt=""
          loading="lazy"
          className="h-60 w-full object-cover sm:h-80 md:h-full"
        />
        <div className="flex flex-col items-start gap-4 p-6 md:p-12">
          <span className="flex size-11 items-center justify-center rounded-[0.875rem] bg-primary text-primary-foreground">
            <Quote className="size-5 fill-current" aria-hidden />
          </span>
          <h2 className="text-[1.75rem] leading-tight font-bold text-foreground md:text-4xl">
            A Message from <span className="text-primary">Our Director</span>
          </h2>
          <blockquote className="flex flex-col gap-4 leading-relaxed text-foreground/80 md:text-[1.0625rem]">
            <p>
              At Taskora, we believe in the power of people — whether you're
              looking for help or offering your skills, our goal is to make life
              easier, more connected, and more productive for everyone.
            </p>
            <p>
              We're building a trusted and user-friendly marketplace where
              individuals, families and businesses can find the right support,
              and create new opportunities together.
            </p>
            <p>Thank you for being part of our journey.</p>
          </blockquote>
          <figcaption className="mt-2 flex flex-col">
            <span
              aria-hidden
              className="text-[2rem] font-bold tracking-widest text-primary italic"
            >
              Saif
            </span>
            <span className="text-[1.0625rem] font-bold text-foreground">
              Saif
            </span>
            <span className="text-sm text-muted-foreground">
              Director, Taskora
            </span>
          </figcaption>
        </div>
      </figure>
    </section>
  );
}
