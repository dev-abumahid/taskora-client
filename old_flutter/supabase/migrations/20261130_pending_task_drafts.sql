-- Run this once in Supabase Dashboard -> SQL Editor to enable cross-device
-- pending task draft persistence (e.g. fill task on Desktop, confirm email &
-- sign in on Mobile without losing form data or photos).

create table if not exists public.pending_task_drafts (
  draft_token text primary key,
  payload jsonb not null,
  created_at timestamptz not null default now()
);

alter table public.pending_task_drafts enable row level security;

-- Lock down direct table access; clients only interact through the two
-- security-definer RPCs below using an unguessable random draft_token.
revoke all on table public.pending_task_drafts from anon, authenticated;

create or replace function public.save_pending_task_draft(
  p_draft_token text,
  p_payload jsonb
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_draft_token is null or char_length(p_draft_token) < 24 then
    raise exception 'Invalid draft token';
  end if;

  if pg_column_size(p_payload) > 4194304 then
    raise exception 'Draft payload too large';
  end if;

  insert into public.pending_task_drafts (draft_token, payload, created_at)
  values (p_draft_token, p_payload, now())
  on conflict (draft_token)
  do update set
    payload = excluded.payload,
    created_at = now();
end;
$$;

create or replace function public.claim_pending_task_draft(
  p_draft_token text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_payload jsonb;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  if p_draft_token is null or char_length(p_draft_token) < 24 then
    return null;
  end if;

  delete from public.pending_task_drafts
  where draft_token = p_draft_token
    and created_at >= now() - interval '7 days'
  returning payload into v_payload;

  -- Clean up stale drafts opportunistically
  delete from public.pending_task_drafts
  where created_at < now() - interval '7 days';

  return v_payload;
end;
$$;

grant execute on function public.save_pending_task_draft(text, jsonb) to anon, authenticated;
grant execute on function public.claim_pending_task_draft(text) to authenticated;
