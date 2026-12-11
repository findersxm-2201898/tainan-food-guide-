-- 在 Supabase SQL Editor 執行此檔。
create extension if not exists pgcrypto;
create table if not exists public.shops (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null check (category in ('在地小吃','甜點冰品','飲品茶飲','正餐鍋物')),
  address text not null,
  description text default '',
  maps_url text default '',
  photos_url text default '',
  image_url text,
  sort_order integer not null default 100,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.shops enable row level security;
drop policy if exists "Public can read published shops" on public.shops;
create policy "Public can read published shops" on public.shops
for select using (is_published = true);
drop policy if exists "Admins can manage shops" on public.shops;
create policy "Admins can manage shops" on public.shops
for all to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

insert into storage.buckets (id, name, public)
values ('restaurant-photos', 'restaurant-photos', true)
on conflict (id) do nothing;
drop policy if exists "Public can view restaurant photos" on storage.objects;
create policy "Public can view restaurant photos" on storage.objects
for select using (bucket_id = 'restaurant-photos');
drop policy if exists "Admins can upload restaurant photos" on storage.objects;
create policy "Admins can upload restaurant photos" on storage.objects
for insert to authenticated
with check (bucket_id = 'restaurant-photos' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "Admins can update restaurant photos" on storage.objects;
create policy "Admins can update restaurant photos" on storage.objects
for update to authenticated
using (bucket_id = 'restaurant-photos' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check (bucket_id = 'restaurant-photos' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "Admins can delete restaurant photos" on storage.objects;
create policy "Admins can delete restaurant photos" on storage.objects
for delete to authenticated
using (bucket_id = 'restaurant-photos' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- 初始 21 間店家資料（若重複執行，請先檢查避免重複匯入）。
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('阿鳳浮水虱目魚羹', '在地小吃', '台南市中西區保安路59號', '虱目魚羹', 'https://www.google.com/maps/search/?api=1&query=%E9%98%BF%E9%B3%B3%E6%B5%AE%E6%B0%B4%E8%99%B1%E7%9B%AE%E9%AD%9A%E7%BE%B9%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E9%98%BF%E9%B3%B3%E6%B5%AE%E6%B0%B4%E8%99%B1%E7%9B%AE%E9%AD%9A%E7%BE%B9%20%E5%8F%B0%E5%8D%97/', 10, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('集品蝦仁飯', '在地小吃', '台南市中西區海安路一段107號', '蝦仁飯', 'https://www.google.com/maps/search/?api=1&query=%E9%9B%86%E5%93%81%E8%9D%A6%E4%BB%81%E9%A3%AF%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E9%9B%86%E5%93%81%E8%9D%A6%E4%BB%81%E9%A3%AF%20%E5%8F%B0%E5%8D%97/', 20, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('矮仔成蝦仁飯', '在地小吃', '台南市中西區海安路一段66號', '蝦仁飯', 'https://www.google.com/maps/search/?api=1&query=%E7%9F%AE%E4%BB%94%E6%88%90%E8%9D%A6%E4%BB%81%E9%A3%AF%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E7%9F%AE%E4%BB%94%E6%88%90%E8%9D%A6%E4%BB%81%E9%A3%AF%20%E5%8F%B0%E5%8D%97/', 30, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('八寶彬圓仔惠', '甜點冰品', '台南市中西區國華街二段99號', '八寶冰、圓仔', 'https://www.google.com/maps/search/?api=1&query=%E5%85%AB%E5%AF%B6%E5%BD%AC%E5%9C%93%E4%BB%94%E6%83%A0%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E5%85%AB%E5%AF%B6%E5%BD%AC%E5%9C%93%E4%BB%94%E6%83%A0%20%E5%8F%B0%E5%8D%97/', 40, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('阿明豬心冬粉', '在地小吃', '台南市中西區保安路72號', '豬心冬粉', 'https://www.google.com/maps/search/?api=1&query=%E9%98%BF%E6%98%8E%E8%B1%AC%E5%BF%83%E5%86%AC%E7%B2%89%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E9%98%BF%E6%98%8E%E8%B1%AC%E5%BF%83%E5%86%AC%E7%B2%89%20%E5%8F%B0%E5%8D%97/', 50, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('鄭記蔥肉餅', '在地小吃', '台南市中西區西門路一段769號', '蔥肉餅', 'https://www.google.com/maps/search/?api=1&query=%E9%84%AD%E8%A8%98%E8%94%A5%E8%82%89%E9%A4%85%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E9%84%AD%E8%A8%98%E8%94%A5%E8%82%89%E9%A4%85%20%E5%8F%B0%E5%8D%97/', 60, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('包成羊肉', '在地小吃', '地址請以地圖最新店家頁面確認', '羊肉湯', 'https://www.google.com/maps/search/?api=1&query=%E5%8C%85%E6%88%90%E7%BE%8A%E8%82%89%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E5%8C%85%E6%88%90%E7%BE%8A%E8%82%89%20%E5%8F%B0%E5%8D%97/', 70, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('福記肉圓', '在地小吃', '台南市中西區府前路一段215號', '肉圓', 'https://www.google.com/maps/search/?api=1&query=%E7%A6%8F%E8%A8%98%E8%82%89%E5%9C%93%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E7%A6%8F%E8%A8%98%E8%82%89%E5%9C%93%20%E5%8F%B0%E5%8D%97/', 80, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('小豪洲沙茶爐', '正餐鍋物', '台南市中西區中山路111號（中山店）', '沙茶爐', 'https://www.google.com/maps/search/?api=1&query=%E5%B0%8F%E8%B1%AA%E6%B4%B2%E6%B2%99%E8%8C%B6%E7%88%90%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E5%B0%8F%E8%B1%AA%E6%B4%B2%E6%B2%99%E8%8C%B6%E7%88%90%20%E5%8F%B0%E5%8D%97/', 90, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('名東蛋糕', '甜點冰品', '台南市中西區民生路二段95號', '現烤蛋糕', 'https://www.google.com/maps/search/?api=1&query=%E5%90%8D%E6%9D%B1%E8%9B%8B%E7%B3%95%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E5%90%8D%E6%9D%B1%E8%9B%8B%E7%B3%95%20%E5%8F%B0%E5%8D%97/', 100, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('Chun純薏仁', '甜點冰品', '台南市中西區友愛街115巷7號', '薏仁甜品', 'https://www.google.com/maps/search/?api=1&query=Chun%E7%B4%94%E8%96%8F%E4%BB%81%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/Chun%E7%B4%94%E8%96%8F%E4%BB%81%20%E5%8F%B0%E5%8D%97/', 110, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('甜又鮮', '飲品茶飲', '台南市中西區府前路一段367號', '特色調飲', 'https://www.google.com/maps/search/?api=1&query=%E7%94%9C%E5%8F%88%E9%AE%AE%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E7%94%9C%E5%8F%88%E9%AE%AE%20%E5%8F%B0%E5%8D%97/', 120, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('藥師的私房紅茶', '飲品茶飲', '台南市中西區府前路一段373號', '紅茶、奶茶', 'https://www.google.com/maps/search/?api=1&query=%E8%97%A5%E5%B8%AB%E7%9A%84%E7%A7%81%E6%88%BF%E7%B4%85%E8%8C%B6%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E8%97%A5%E5%B8%AB%E7%9A%84%E7%A7%81%E6%88%BF%E7%B4%85%E8%8C%B6%20%E5%8F%B0%E5%8D%97/', 130, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('宣福居', '飲品茶飲', '台南市中西區民生路二段125號', '紅茶、鮮奶茶', 'https://www.google.com/maps/search/?api=1&query=%E5%AE%A3%E7%A6%8F%E5%B1%85%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E5%AE%A3%E7%A6%8F%E5%B1%85%20%E5%8F%B0%E5%8D%97/', 140, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('品佳菊花茶', '飲品茶飲', '台南市中西區大勇街12號', '菊花茶、冬瓜茶', 'https://www.google.com/maps/search/?api=1&query=%E5%93%81%E4%BD%B3%E8%8F%8A%E8%8A%B1%E8%8C%B6%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E5%93%81%E4%BD%B3%E8%8F%8A%E8%8A%B1%E8%8C%B6%20%E5%8F%B0%E5%8D%97/', 150, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('小西腳青草茶', '飲品茶飲', '地址請以地圖最新店家頁面確認', '青草茶', 'https://www.google.com/maps/search/?api=1&query=%E5%B0%8F%E8%A5%BF%E8%85%B3%E9%9D%92%E8%8D%89%E8%8C%B6%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E5%B0%8F%E8%A5%BF%E8%85%B3%E9%9D%92%E8%8D%89%E8%8C%B6%20%E5%8F%B0%E5%8D%97/', 160, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('豆奶宗', '飲品茶飲', '地址請以地圖最新店家頁面確認', '豆奶、早餐飲品', 'https://www.google.com/maps/search/?api=1&query=%E8%B1%86%E5%A5%B6%E5%AE%97%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E8%B1%86%E5%A5%B6%E5%AE%97%20%E5%8F%B0%E5%8D%97/', 170, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('六千泓佐牛肉湯', '在地小吃', '台南市中西區海安路一段63號', '牛肉湯', 'https://www.google.com/maps/search/?api=1&query=%E5%85%AD%E5%8D%83%E6%B3%93%E4%BD%90%E7%89%9B%E8%82%89%E6%B9%AF%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E5%85%AD%E5%8D%83%E6%B3%93%E4%BD%90%E7%89%9B%E8%82%89%E6%B9%AF%20%E5%8F%B0%E5%8D%97/', 180, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('醇涎坊古早味鍋燒意麵', '在地小吃', '台南市中西區保安路53號', '古早味鍋燒意麵', 'https://www.google.com/maps/search/?api=1&query=%E9%86%87%E6%B6%8E%E5%9D%8A%E5%8F%A4%E6%97%A9%E5%91%B3%E9%8D%8B%E7%87%92%E6%84%8F%E9%BA%B5%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E9%86%87%E6%B6%8E%E5%9D%8A%E5%8F%A4%E6%97%A9%E5%91%B3%E9%8D%8B%E7%87%92%E6%84%8F%E9%BA%B5%20%E5%8F%B0%E5%8D%97/', 190, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('阿龍香腸熟肉', '在地小吃', '台南市中西區保安路34號', '香腸熟肉', 'https://www.google.com/maps/search/?api=1&query=%E9%98%BF%E9%BE%8D%E9%A6%99%E8%85%B8%E7%86%9F%E8%82%89%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E9%98%BF%E9%BE%8D%E9%A6%99%E8%85%B8%E7%86%9F%E8%82%89%20%E5%8F%B0%E5%8D%97/', 200, true);
insert into public.shops (name, category, address, description, maps_url, photos_url, sort_order, is_published) values ('葉家小卷米粉', '在地小吃', '台南市中西區國華街二段142號', '小卷米粉', 'https://www.google.com/maps/search/?api=1&query=%E8%91%89%E5%AE%B6%E5%B0%8F%E5%8D%B7%E7%B1%B3%E7%B2%89%20%E5%8F%B0%E5%8D%97', 'https://www.google.com/maps/search/%E8%91%89%E5%AE%B6%E5%B0%8F%E5%8D%B7%E7%B1%B3%E7%B2%89%20%E5%8F%B0%E5%8D%97/', 210, true);