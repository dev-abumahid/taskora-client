import { ArticleBody } from "@/components/blog-details/article-body";
import { ArticleHeader } from "@/components/blog-details/article-header";
import { ArticleSkeleton } from "@/components/blog-details/article-skeleton";
import { BlogNavLink } from "@/components/blog-details/blog-nav-link";
import { QueryState } from "@/components/shared/query-state";
import { getApiErrorMessage } from "@/lib/api-error";
import { useGetBlogQuery } from "@/redux/apis/blog.api";
import { useParams } from "react-router";

/** A single blog article: header with cover, then the article body. */
export default function BlogDetailsPage() {
  const { articleId = "" } = useParams();
  const {
    data: article,
    isLoading,
    isError,
    error,
    refetch,
  } = useGetBlogQuery(articleId, { skip: !articleId });

  return (
    <article className="pb-16">
      <div className="mx-auto max-w-176 px-5 py-3 sm:px-10 lg:max-w-300">
        <BlogNavLink variant="back" />
      </div>

      <QueryState
        isLoading={isLoading}
        isError={isError || !articleId}
        isEmpty={!article}
        onRetry={refetch}
        loading={<ArticleSkeleton />}
        errorMessage={getApiErrorMessage(
          error,
          "This article could not be loaded.",
        )}
        emptyMessage="This article could not be found."
        className="min-h-[50dvh] px-5"
      >
        {article && (
          <>
            <ArticleHeader article={article} />
            <div className="mx-auto max-w-176 px-5 pt-8 sm:pt-12">
              <ArticleBody body={article.description} />
              <hr className="my-10 border-border" />
              <div className="flex justify-end">
                <BlogNavLink variant="all" />
              </div>
            </div>
          </>
        )}
      </QueryState>
    </article>
  );
}
