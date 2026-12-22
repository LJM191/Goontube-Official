-- The count triggers ran with the caller's rights, so RLS silently blocked updates
-- to videos/channels owned by someone else and like/subscriber counts drifted.
alter function public.sync_video_counts() security definer;
alter function public.sync_channel_counts() security definer;
revoke execute on function public.sync_video_counts() from public, anon, authenticated;
revoke execute on function public.sync_channel_counts() from public, anon, authenticated;

update public.videos v set
  like_count = (select count(*) from public.video_reactions r where r.video_id = v.id and r.reaction = 'like'),
  dislike_count = (select count(*) from public.video_reactions r where r.video_id = v.id and r.reaction = 'dislike'),
  comment_count = (select count(*) from public.comments c where c.video_id = v.id);

update public.channels c set
  subscriber_count = (select count(*) from public.subscriptions s where s.channel_id = c.id);
