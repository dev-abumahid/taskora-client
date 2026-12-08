import { BlogSearchForm } from "./blog-search-form";

type BlogHeroProps = {
  search: string;
  onSearch: (search: string) => void;
};

/** "Tips, Guides & Ideas for Everyday Tasks" with the article search. */
export function BlogHero({ search, onSearch }: BlogHeroProps) {
  return (
    <section
      aria-labelledby="blog-title"
      className="bg-linear-to-r from-primary/5 to-primary/12 px-5 sm:px-6 lg:px-12"
    >
      <div className="mx-auto flex max-w-300 flex-col-reverse items-center gap-6.5 md:flex-row md:items-end md:gap-6">
        <div className="flex w-full flex-1 flex-col items-start gap-4 pb-8 md:py-14 lg:gap-5">
          <p className="flex items-center gap-2.5 rounded-full bg-card py-1.75 pr-4 pl-2 shadow-md shadow-primary/10">
            <span className="rounded-full bg-primary px-2.5 py-1 text-xs font-bold tracking-wider text-primary-foreground">
              TASKORA
            </span>
            <span className="text-sm font-bold text-primary">Blog</span>
          </p>

          <h1
            id="blog-title"
            className="text-[2rem] leading-[1.12] font-bold tracking-tight text-foreground sm:text-5xl lg:text-[4.125rem] lg:leading-[1.06]"
          >
            Tips, Guides &amp; Ideas <br className="hidden lg:block" />
            for <span className="text-primary">Everyday Tasks</span>
          </h1>

          <p className="max-w-140 text-[0.95rem] font-medium text-foreground/80 lg:text-lg">
            Helpful articles, how-to guides and marketplace tips to help you get
            more done with Taskora.
          </p>

          <div className="mt-1 w-full lg:mt-2">
            <BlogSearchForm defaultValue={search} onSearch={onSearch} />
          </div>
        </div>

        <img
          src="/images/blog/hero.webp"
          alt=""
          className="h-62.5 w-auto max-w-full shrink-0 object-contain object-bottom pt-6 md:h-95 md:pt-0"
        />
      </div>
    </section>
  );
}
