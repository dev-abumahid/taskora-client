import {
  toChatContact,
  toChatMessage,
  toChatPeer,
  toPage,
} from "@/lib/chat-normalize";
import type {
  T_chat_contacts_page,
  T_chat_kind,
  T_chat_message,
  T_chat_messages_page,
  T_chat_peer,
  T_chat_ref,
  T_chat_send,
} from "@/types/chat";
import type {
  T_create_conversation_body,
  T_create_conversation_data,
} from "@/types/seeker";
import type { ApiResponse } from "@/types/global.types";
import { baseApi } from "../baseApi";

export const CHAT_PAGE_SIZE = 30;

/** REST base of each chat kind. */
const BASE: Record<T_chat_kind, string> = {
  direct: "/conversations",
  warning: "/warning-threads",
  support: "/support-tickets",
};

const roomUrl = ({ kind, id }: T_chat_ref) =>
  `${BASE[kind]}/${encodeURIComponent(id)}`;

/** Admins read and post messages through /admin/…; users directly. */
const messagesUrl = (ref: T_chat_ref) =>
  `${ref.admin ? "/admin" : ""}${roomUrl(ref)}/messages`;

const listTag = (kind: T_chat_kind) => ({ type: "CHAT" as const, id: kind });
const peerTag = ({ kind, id }: T_chat_ref) => ({
  type: "CHAT" as const,
  id: `peer-${kind}-${id}`,
});

export const chatApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Conversations / warning threads / support tickets; next page on scroll. */
    getChatList: builder.infiniteQuery<
      T_chat_contacts_page,
      { kind: T_chat_kind; search?: string; admin?: boolean },
      number
    >({
      infiniteQueryOptions: {
        initialPageParam: 1,
        getNextPageParam: (last) =>
          last.items.length > 0 && last.page < last.totalPages
            ? last.page + 1
            : undefined,
      },
      query: ({ queryArg: { kind, search, admin }, pageParam }) => ({
        url: `${admin ? "/admin" : ""}${BASE[kind]}`,
        method: "GET",
        params: {
          page: pageParam,
          limit: CHAT_PAGE_SIZE,
          sortBy: "createdAt",
          order: "DESC",
          ...(search ? { search } : {}),
        },
      }),
      transformResponse: (response: unknown, _meta, { queryArg }) => {
        const page = toPage(response);
        return {
          ...page,
          items: page.items.map((item) =>
            toChatContact(queryArg.kind, item, queryArg.admin),
          ),
        };
      },
      providesTags: (_result, _error, { kind }) => [listTag(kind)],
    }),

    /** Unread messages of one kind (GET …/unread-count). */
    getChatUnreadCount: builder.query<number, T_chat_kind>({
      query: (kind) => ({ url: `${BASE[kind]}/unread-count`, method: "GET" }),
      transformResponse: (response: { data?: { count?: number } }) =>
        response.data?.count ?? 0,
      providesTags: (_result, _error, kind) => [listTag(kind)],
    }),

    /** Name, email and avatar of the other side; closed / deleted flag. */
    getChatPeer: builder.query<T_chat_peer, T_chat_ref>({
      query: (ref) => ({ url: roomUrl(ref), method: "GET" }),
      transformResponse: (response: { data?: unknown }, _meta, { kind }) =>
        toChatPeer(kind, response.data),
      providesTags: (_result, _error, ref) => [peerTag(ref)],
    }),

    /** Messages, newest first; older pages load on scroll up. */
    getChatMessages: builder.infiniteQuery<
      T_chat_messages_page,
      T_chat_ref,
      number
    >({
      infiniteQueryOptions: {
        initialPageParam: 1,
        getNextPageParam: (last) =>
          last.items.length > 0 && last.page < last.totalPages
            ? last.page + 1
            : undefined,
      },
      query: ({ queryArg, pageParam }) => ({
        url: messagesUrl(queryArg),
        method: "GET",
        params: {
          page: pageParam,
          limit: CHAT_PAGE_SIZE,
          sortBy: "createdAt",
          order: "DESC",
        },
      }),
      transformResponse: (response: unknown) => {
        const page = toPage(response);
        return { ...page, items: page.items.map(toChatMessage) };
      },
      keepUnusedDataFor: 30,
    }),

    /** Sends a message and adds it to the open conversation. */
    sendChatMessage: builder.mutation<T_chat_message, T_chat_send>({
      query: ({ body, attachments, ...ref }) => ({
        url: messagesUrl(ref),
        method: "POST",
        body: {
          body,
          ...(attachments.length > 0 && {
            // Direct messages keep name / type; admin threads take URLs.
            attachments:
              ref.kind === "direct"
                ? attachments
                : attachments.map((attachment) => attachment.url),
          }),
        },
      }),
      transformResponse: (response: { data?: unknown }) =>
        toChatMessage(response.data),
      async onQueryStarted({ kind, id, admin }, { dispatch, queryFulfilled }) {
        const { data } = await queryFulfilled;
        dispatch(addChatMessage({ kind, id, admin }, data));
      },
      invalidatesTags: (_result, error, { kind }) =>
        error ? [] : [listTag(kind)],
    }),

    /** Marks a conversation read; clears its unread badge. */
    markChatRead: builder.mutation<void, T_chat_ref>({
      query: (ref) =>
        ref.kind === "direct"
          ? { url: `${roomUrl(ref)}/read`, method: "PATCH" }
          : { url: `${roomUrl(ref)}/messages/read`, method: "POST" },
      invalidatesTags: (_result, error, { kind }) =>
        error ? [] : [listTag(kind)],
    }),

    /** Admin: closes a warning thread; the user can no longer reply. */
    closeWarningThread: builder.mutation<void, string>({
      query: (id) => ({
        url: `/admin/warning-threads/${encodeURIComponent(id)}/close`,
        method: "POST",
      }),
      invalidatesTags: (_result, error, id) =>
        error
          ? []
          : [listTag("warning"), peerTag({ kind: "warning", id, admin: true })],
    }),

    /** Admin: the thread as a PDF, base64-encoded (GET …/export.pdf). */
    exportChatPdf: builder.mutation<string, T_chat_ref>({
      query: (ref) => ({
        url: `/admin${roomUrl(ref)}/export.pdf`,
        method: "GET",
      }),
      transformResponse: (response: { data?: { data?: string } }) =>
        response.data?.data ?? "",
    }),

    /** Starts a new direct conversation with a user (POST /conversations). */
    createConversation: builder.mutation<
      ApiResponse<T_create_conversation_data>,
      T_create_conversation_body
    >({
      query: (body) => ({
        url: "/conversations",
        method: "POST",
        body,
      }),
      invalidatesTags: (_result, error) => (error ? [] : [listTag("direct")]),
    }),
  }),
});

/** Puts a message at the bottom of an open conversation, once. */
export function addChatMessage(ref: T_chat_ref, message: T_chat_message) {
  return chatApi.util.updateQueryData("getChatMessages", ref, (draft) => {
    const exists = draft.pages.some((page) =>
      page.items.some((item) => item.id === message.id),
    );
    if (!exists) draft.pages[0]?.items.unshift(message);
  });
}

export const refreshChatList = (kind: T_chat_kind) =>
  chatApi.util.invalidateTags([listTag(kind)]);

export const {
  useGetChatListInfiniteQuery,
  useGetChatUnreadCountQuery,
  useGetChatPeerQuery,
  useGetChatMessagesInfiniteQuery,
  useSendChatMessageMutation,
  useMarkChatReadMutation,
  useCreateConversationMutation,
  useCloseWarningThreadMutation,
  useExportChatPdfMutation,
} = chatApi;
