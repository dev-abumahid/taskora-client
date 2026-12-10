import { AdminBlogHeader } from "@/components/admin-blog/admin-blog-header";
import { BlogArticleList } from "@/components/admin-blog/blog-article-list";
import {
  BlogEditorDialog,
  type BlogEditorTarget,
} from "@/components/admin-blog/blog-editor-dialog";
import { BlogListToolbar } from "@/components/admin-blog/blog-list-toolbar";
import { DeleteBlogDialog } from "@/components/admin-blog/delete-blog-dialog";
import { StatusNotice } from "@/components/admin-blog/status-notice";
import { UserListCard } from "@/components/admin-users/user-list-card";
import { useBlogFilters } from "@/components/blog/blog-filters";
import { useGetBlogsQuery } from "@/redux/apis/blog.api";
import type { T_blog_article } from "@/types/blog";
import { useState } from "react";

const PAGE_SIZE = 10;

/** Admin blog library: search, write, edit and delete articles. */
export default function AdminBlogManagementPage() {
  const { filters, setFilters } = useBlogFilters();
  const { data, isLoading, isFetching, isError, refetch } = useGetBlogsQuery({
    page: filters.page,
    limit: PAGE_SIZE,
    sortBy: "createdAt",
    order: "DESC",
    ...(filters.search && { search: filters.search }),
  });
  const list = data?.data;
  const articles = list?.items ?? [];

  const [editing, setEditing] = useState<BlogEditorTarget>(null);
  const [deleting, setDeleting] = useState<T_blog_article | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  const onSaved = (created: boolean) => {
    setEditing(null);
    setNotice(created ? "Article published." : "Article saved.");
    // A new article is newest, so show the first page without a search.
    if (created) setFilters({ page: 1, search: "" });
  };

  const onDeleted = () => {
    setNotice("Article deleted.");
    if (articles.length === 1 && filters.page > 1) {
      setFilters({ page: filters.page - 1 });
    }
  };

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <AdminBlogHeader
        onNew={() => {
          setNotice(null);
          setEditing("new");
        }}
      />
      <StatusNotice message={notice} onDismiss={() => setNotice(null)} />

      <UserListCard
        isLoading={isLoading}
        isFetching={isFetching}
        isError={isError && !list}
        isEmpty={articles.length === 0}
        onRetry={refetch}
        errorMessage="We couldn't load the articles."
        emptyMessage={
          filters.search
            ? "No matching articles."
            : "No published articles yet."
        }
        pagination={list}
        onPageChange={(page) => setFilters({ page })}
        header={
          <BlogListToolbar
            search={filters.search}
            total={list?.total}
            onSearch={(search) => setFilters({ search })}
          />
        }
      >
        <BlogArticleList
          articles={articles}
          onEdit={(article) => {
            setNotice(null);
            setEditing({ id: article.id });
          }}
          onDelete={setDeleting}
        />
      </UserListCard>

      <BlogEditorDialog
        target={editing}
        onClose={() => setEditing(null)}
        onSaved={onSaved}
      />
      <DeleteBlogDialog
        article={deleting}
        onClose={() => setDeleting(null)}
        onDeleted={onDeleted}
      />
    </div>
  );
}
