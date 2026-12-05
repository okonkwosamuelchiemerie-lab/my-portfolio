-- Run this once in Supabase: SQL Editor > New query > paste > Run.

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  tags text[] default '{}',
  image_url text,
  live_url text,
  link2_label text,
  link2_url text,
  position int not null default 0,
  created_at timestamptz default now()
);

alter table public.projects enable row level security;

-- Anyone can read projects (so your site can show them)
drop policy if exists "projects public read" on public.projects;
create policy "projects public read" on public.projects for select using (true);

-- Only YOUR login can add, change or delete
drop policy if exists "projects owner write" on public.projects;
create policy "projects owner write" on public.projects for all
  using ((auth.jwt() ->> 'email') = 'okonkwosamuelchiemerie@gmail.com')
  with check ((auth.jwt() ->> 'email') = 'okonkwosamuelchiemerie@gmail.com');

-- Storage for screenshots
insert into storage.buckets (id, name, public) values ('project-images', 'project-images', true)
  on conflict (id) do nothing;

drop policy if exists "project images public read" on storage.objects;
create policy "project images public read" on storage.objects for select
  using (bucket_id = 'project-images');

drop policy if exists "project images owner write" on storage.objects;
create policy "project images owner write" on storage.objects for all
  using (bucket_id = 'project-images' and (auth.jwt() ->> 'email') = 'okonkwosamuelchiemerie@gmail.com')
  with check (bucket_id = 'project-images' and (auth.jwt() ->> 'email') = 'okonkwosamuelchiemerie@gmail.com');

-- Your current projects, so nothing disappears when you switch on the admin
insert into public.projects (title, description, tags, image_url, live_url, link2_label, link2_url, position) values
('Aurelle Marketplace','A multi-vendor fashion and beauty marketplace where independent boutiques open shops, list products and chat with buyers, with an admin panel for approving sellers and Paystack checkout in test mode.',array['HTML','CSS','JavaScript','Supabase'],'aurelle.jpg','https://aurelle-marketplace.netlify.app/',null,null,1),
('Godly Seeds Christian College','A school website with online admissions, academics, staff, gallery, news and events pages for a junior and senior secondary school.',array['HTML','CSS','JavaScript'],'godly-seeds.jpg','https://godly-seeds-christian-college.vercel.app/',null,null,2),
('ApexCrypto Website','A multi-page cryptocurrency platform site with price listings, trending tokens, earn and payment pages, plus login and signup screens.',array['HTML','CSS','JavaScript'],'apex-crypto.jpg','https://apexcrypto-site.vercel.app/home_crypto.html','View Prices','https://apexcrypto-site.vercel.app/Prices.html',3),
('Brand Identity System','Complete brand identity including logo, color palette, typography, and design guidelines.',array['Figma','Illustrator','Branding'],'https://images.unsplash.com/photo-1558655146-9f40138edfeb?w=800&h=500&fit=crop',null,'View on Figma','https://www.figma.com/proto/8cDfmlRZECRITtYgtXdDQj/PROJECT?node-id=305-6&t=jRQCwSOfsVytlKXF-1',4),
('Paws & Pedigree Kennel','A responsive website for a dog breeding kennel featuring puppy listings, health guarantees, and customer testimonials.',array['HTML','CSS','JavaScript'],'https://images.unsplash.com/photo-1587300003388-59208cc962cb?w=800&h=500&fit=crop','https://paws-and-pedigree.vercel.app/',null,null,5);
