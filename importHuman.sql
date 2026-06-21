--
-- PostgreSQL database dump
-- Структура и данные построены ТОЛЬКО на основе файлов импорта:
--   Tovar.xlsx, user_import.xlsx, Заказ_import.xlsx,
--   Пункты_выдачи_import.xlsx, Товары_в_заказе_import.xlsx
-- Из эталонного db_import.sql взяты только названия таблиц/столбцов
-- (для сопоставления смысла полей). Структура столбцов проверена
-- на соответствие предыдущим версиям и скорректирована при необходимости.
--
-- ПРИМЕЧАНИЕ ПО ДАННЫМ: в Заказ_import.xlsx столбец называется
-- "ФИО авторизированного клиента", но фактически содержит числовые
-- ID пользователей (7-10), а не текстовые ФИО. Проверка показала,
-- что эти ID соответствуют записям с ролью "Авторизированный клиент"
-- в user_import.xlsx. Поэтому это поле, как и раньше, обрабатывается
-- как client_id (внешний ключ на users.id), название столбца в файле
-- не отражает фактический тип данных.
--
-- Аномалий данных (невалидные даты, нечисловые "номер дома")
-- в этом наборе файлов не обнаружено — структура столбцов
-- полностью соответствует типам из эталонного примера.
--

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

-- ======================================================================
-- DROP (на случай повторного запуска)
-- ======================================================================
DROP TABLE IF EXISTS public.order_items CASCADE;
DROP TABLE IF EXISTS public.orders CASCADE;
DROP TABLE IF EXISTS public.item CASCADE;
DROP TABLE IF EXISTS public.pick_up_point CASCADE;
DROP TABLE IF EXISTS public.users CASCADE;

-- ======================================================================
-- ТАБЛИЦА: item  (источник: Tovar.xlsx)
-- ======================================================================
CREATE TABLE public.item (
    id integer NOT NULL,
    article character varying NOT NULL,
    item_name character varying NOT NULL,
    measurement character varying NOT NULL,
    price integer NOT NULL,
    postavshik character varying NOT NULL,
    proizvoditel character varying NOT NULL,
    category character varying NOT NULL,
    discount integer NOT NULL,
    item_count integer NOT NULL,
    discription character varying NOT NULL,
    photo character varying NOT NULL,
    CONSTRAINT item_pkey PRIMARY KEY (id)
);

-- ======================================================================
-- ТАБЛИЦА: users  (источник: user_import.xlsx)
-- ======================================================================
CREATE TABLE public.users (
    id integer NOT NULL,
    user_role character varying NOT NULL,
    full_name character varying NOT NULL,
    login character varying NOT NULL,
    user_password character varying NOT NULL,
    CONSTRAINT users_pkey PRIMARY KEY (id)
);

-- ======================================================================
-- ТАБЛИЦА: pick_up_point  (источник: Пункты_выдачи_import.xlsx)
-- ======================================================================
CREATE TABLE public.pick_up_point (
    id integer NOT NULL,
    idx character varying NOT NULL,
    city character varying NOT NULL,
    street character varying NOT NULL,
    home_number integer NOT NULL,
    CONSTRAINT pick_up_point_pkey PRIMARY KEY (id)
);

-- ======================================================================
-- ТАБЛИЦА: orders  (источник: Заказ_import.xlsx)
-- ======================================================================
CREATE TABLE public.orders (
    id integer NOT NULL,
    order_date date NOT NULL,
    delivery_date date NOT NULL,
    pick_up_id integer,
    client_id integer,
    code integer NOT NULL,
    status character varying NOT NULL,
    CONSTRAINT orders_pkey PRIMARY KEY (id),
    CONSTRAINT orders_pick_up_id_fkey FOREIGN KEY (pick_up_id) REFERENCES public.pick_up_point(id),
    CONSTRAINT orders_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.users(id)
);

-- ======================================================================
-- ТАБЛИЦА: order_items  (источник: Товары_в_заказе_import.xlsx)
-- ======================================================================
CREATE TABLE public.order_items (
    id integer NOT NULL,
    item_id integer,
    items_count integer NOT NULL,
    orders_id integer,
    CONSTRAINT order_items_pkey PRIMARY KEY (id),
    CONSTRAINT order_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item(id),
    CONSTRAINT order_items_orders_id_fkey FOREIGN KEY (orders_id) REFERENCES public.orders(id)
);

-- ======================================================================
-- ДАННЫЕ: item (из Tovar.xlsx)
-- ======================================================================
INSERT INTO public.item (id, article, item_name, measurement, price, postavshik, proizvoditel, category, discount, item_count, discription, photo) VALUES
(1, 'А112Т4', 'Прихожая Фаворит 1 1420х2056х352ммм Дуб Делано/Цемент Светлый SV-М 1 шт', 'шт.', 9577, 'Стройландия', 'SVМЕБЕЛЬ', 'Прихожая', 10, 0, 'Удивительно функциональная и практичная прихожая Фаворит 1, обладая характерными чертами Скандинавского стиля, выглядит эффектно и способна задать тон интерьеру дома, встречая вас и ваших гостей.', '1.jpg'),
(2, 'G843H5', 'Прихожая в коридор Твист с зеркалом мебель со шкафами, 120х37х202 см', 'шт.', 8803, 'Стройландия', 'Мебелони', 'Прихожая', 25, 9, 'Этот стеллаж со шкафом в прихожую комнату станет отличным элементом для вашего интерьера. Мебель для дома обеспечивает удобное хранение перчаток, шапок, зонтов, сумок и других аксессуаров.', '2.jpg'),
(3, 'D325D4', 'Угловой диван Кромма Инвуд Лайт, серый двухместный диван, Velutto 32', 'шт.', 29125, 'Кромма', 'Инвуд', 'Диван', 5, 12, 'Угловой диван Инвуд Лайт 2 - стильный и комфортный диван подойдет для комнаты любого размера.', '3.jpg'),
(4, 'S432T5', 'Обувница RIDBERG, с вешалкой, стальная, 170x60x26 см, 5 полок, вместимость до 15 пар', 'шт.', 885, 'Кромма', 'RIDBERG', 'Обувница', 15, 15, 'Обувница Ridberg с 5 полками и вешалкой - идеальное решение для организации хранения обуви в прихожей или гардеробной.', '4.jpg'),
(5, 'F325D4', 'Диван, Прямой диван, Диван-кровать Сити темно-коричневый. Квест-33', 'шт.', 14322, 'ЗолотоеРуно', 'Инвуд', 'Диван', 18, 3, 'Прямой диван-кровать Сити - это современное и функциональное решение для вашего дома.', '5.jpg'),
(6, 'G432G6', 'Пуф трансформер кровать раскладушка светло-коричневый велюр', 'шт.', 6149, 'KRYLOVMANUFACTURA', 'Инвуд', 'Пуф', 22, 3, 'Пуф трансформер 5в1 представляет собой уникальное сочетание функций, выступая в качестве пуфика, столика, кресла, шезлонга и дополнительного спального места.', '6.jpg'),
(7, 'H542F5', 'Диван, Прямой диван, диван кровать, Рио симпл механизм Пантограф. Симпл-16', 'шт.', 20708, 'ЗолотоеРуно', 'Инвуд', 'Диван', 4, 5, 'Диван Рио симпл от "Золотое Руно" - это сочетание комфорта, функциональности и стильного дизайна.', '7.jpg'),
(8, 'C346F5', 'Полка настенная ромб Лофт, черная, 40 см', 'шт.', 2843, 'KRYLOVMANUFACTURA', 'RIDBERG', 'Полка', 5, 4, 'Полочки для цветов в стиле лофт. Подойдут как для цветов, так и в качестве декоративного элемента. Полки подойдут для дома, офиса, кафе, ресторана.', '8.jpg'),
(9, 'F256G6', 'Стулья для кухни', 'шт.', 4760, 'KRYLOVMANUFACTURA', 'RIDBERG', 'Стул', 6, 2, 'Набор из четырех стульев в лофт-дизайне станет любимой мебелью для отдыха и подойдет для взрослых и детей.', '9.jpg'),
(10, 'J532V5', 'Магнитная полка, для холодильника, металл, 3шт, универсальная, чёрная', 'шт.', 1387, 'KRYLOVMANUFACTURA', 'RIDBERG', 'Полка', 8, 6, 'Магнитная полка для холодильника - это удобный и практичный аксессуар, который поможет организовать пространство в вашем доме.', '10.jpg');

-- ======================================================================
-- ДАННЫЕ: users (из user_import.xlsx)
-- ======================================================================
INSERT INTO public.users (id, user_role, full_name, login, user_password) VALUES
(1, 'Администратор', 'Никифорова Анна Семеновна', '94d5ous@gmail.com', 'uzWC67'),
(2, 'Администратор', 'Стелина Евгения Петровна', 'uth4iz@mail.com', '2L6KZG'),
(3, 'Администратор', 'Никифорова Весения Николаевна', '5d4zbu@tutanota.com', 'rwVDh9'),
(4, 'Менеджер', 'Сазонов Руслан Германович', 'ptec8ym@yahoo.com', 'LdNyos'),
(5, 'Менеджер', 'Одинцов Серафим Артёмович', '1qz4kw@mail.com', 'gynQMT'),
(6, 'Менеджер', 'Старикова Елена Павловна', '4np6se@mail.com', 'AtnDjr'),
(7, 'Авторизированный клиент', 'Степанов Михаил Артёмович', 'yzls62@outlook.com', 'JlFRCZ'),
(8, 'Авторизированный клиент', 'Михайлюк Анна Вячеславовна', '1diph5e@tutanota.com', '8ntwUp'),
(9, 'Авторизированный клиент', 'Ситдикова Елена Анатольевна', 'tjde7c@yahoo.com', 'YOyhfR'),
(10, 'Авторизированный клиент', 'Ворсин Петр Евгеньевич', 'wpmrc3do@tutanota.com', 'RSbvHv');

-- ======================================================================
-- ДАННЫЕ: pick_up_point (из Пункты_выдачи_import.xlsx)
-- ======================================================================
INSERT INTO public.pick_up_point (id, idx, city, street, home_number) VALUES
(1, '420151', 'г. Лесной', 'ул. Вишневая', 32),
(2, '125061', 'г. Лесной', 'ул. Подгорная', 8),
(3, '630370', 'г. Лесной', 'ул. Шоссейная', 24),
(4, '400562', 'г. Лесной', 'ул. Зеленая', 32),
(5, '614510', 'г. Лесной', 'ул. Маяковского', 47),
(6, '410542', 'г. Лесной', 'ул. Светлая', 46),
(7, '620839', 'г. Лесной', 'ул. Цветочная', 8),
(8, '443890', 'г. Лесной', 'ул. Коммунистическая', 1),
(9, '603379', 'г. Лесной', 'ул. Спортивная', 46),
(10, '603721', 'г. Лесной', 'ул. Гоголя', 41),
(11, '410172', 'г. Лесной', 'ул. Северная', 13),
(12, '614611', 'г. Лесной', 'ул. Молодежная', 50),
(13, '454311', 'г. Лесной', 'ул. Новая', 19),
(14, '660007', 'г. Лесной', 'ул. Октябрьская', 19),
(15, '603036', 'г. Лесной', 'ул. Садовая', 4),
(16, '394060', 'г. Лесной', 'ул. Фрунзе', 43),
(17, '410661', 'г. Лесной', 'ул. Школьная', 50),
(18, '625590', 'г. Лесной', 'ул. Коммунистическая', 20),
(19, '625683', 'г. Лесной', 'ул. 8 Марта', 5),
(20, '450983', 'г. Лесной', 'ул. Комсомольская', 26),
(21, '394782', 'г. Лесной', 'ул. Чехова', 3),
(22, '603002', 'г. Лесной', 'ул. Дзержинского', 28),
(23, '450558', 'г. Лесной', 'ул. Набережная', 30),
(24, '344288', 'г. Лесной', 'ул. Чехова', 1),
(25, '614164', 'г. Лесной', 'ул. Степная', 30),
(26, '394242', 'г. Лесной', 'ул. Коммунистическая', 43),
(27, '660540', 'г. Лесной', 'ул. Солнечная', 25),
(28, '125837', 'г. Лесной', 'ул. Шоссейная', 40),
(29, '125703', 'г. Лесной', 'ул. Партизанская', 49),
(30, '625283', 'г. Лесной', 'ул. Победы', 46),
(31, '614753', 'г. Лесной', 'ул. Полевая', 35),
(32, '426030', 'г. Лесной', 'ул. Маяковского', 44),
(33, '450375', 'г. Лесной', 'ул. Клубная', 44),
(34, '625560', 'г. Лесной', 'ул. Некрасова', 12),
(35, '630201', 'г. Лесной', 'ул. Комсомольская', 17),
(36, '190949', 'г. Лесной', 'ул. Мичурина', 26);

-- ======================================================================
-- ДАННЫЕ: orders (из Заказ_import.xlsx)
-- ======================================================================
INSERT INTO public.orders (id, order_date, delivery_date, pick_up_id, client_id, code, status) VALUES
(1, '2024-02-27', '2024-04-20', 1, 7, 901, 'Новый '),
(2, '2024-09-28', '2024-04-21', 11, 8, 902, 'Новый '),
(3, '2024-03-21', '2024-04-22', 2, 9, 903, 'Новый '),
(4, '2024-02-20', '2024-04-23', 11, 10, 904, 'Завершен'),
(5, '2024-03-17', '2024-04-24', 2, 7, 905, 'Завершен'),
(6, '2024-03-01', '2024-04-25', 15, 8, 906, 'Завершен'),
(7, '2024-03-01', '2024-04-26', 3, 9, 907, 'Завершен'),
(8, '2024-03-31', '2024-04-27', 19, 10, 908, 'Новый '),
(9, '2024-04-02', '2024-04-28', 5, 9, 909, 'Новый '),
(10, '2024-04-03', '2024-04-29', 19, 10, 910, 'Новый ');

-- ======================================================================
-- ДАННЫЕ: order_items (из Товары_в_заказе_import.xlsx)
-- ======================================================================
INSERT INTO public.order_items (id, item_id, items_count, orders_id) VALUES
(1, 1, 2, 1),
(2, 2, 1, 2),
(3, 3, 10, 3),
(4, 5, 5, 4),
(5, 6, 20, 5),
(6, 1, 2, 6),
(7, 2, 1, 7),
(8, 3, 10, 8),
(9, 5, 5, 9),
(10, 6, 20, 10),
(11, 2, 2, 1),
(12, 1, 1, 2),
(13, 4, 10, 3),
(14, 3, 4, 4),
(15, 7, 20, 5),
(16, 2, 2, 6),
(17, 1, 1, 7),
(18, 4, 10, 8),
(19, 3, 4, 9),
(20, 7, 20, 10);

-- ======================================================================
-- ПОСЛЕДОВАТЕЛЬНОСТИ (sequences) для автоинкремента id
-- ======================================================================
CREATE SEQUENCE public.item_id_seq;
ALTER SEQUENCE public.item_id_seq OWNED BY public.item.id;
ALTER TABLE public.item ALTER COLUMN id SET DEFAULT nextval('public.item_id_seq');
SELECT pg_catalog.setval('public.item_id_seq', (SELECT MAX(id) FROM public.item), true);

CREATE SEQUENCE public.users_id_seq;
ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;
ALTER TABLE public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq');
SELECT pg_catalog.setval('public.users_id_seq', (SELECT MAX(id) FROM public.users), true);

CREATE SEQUENCE public.pick_up_point_id_seq;
ALTER SEQUENCE public.pick_up_point_id_seq OWNED BY public.pick_up_point.id;
ALTER TABLE public.pick_up_point ALTER COLUMN id SET DEFAULT nextval('public.pick_up_point_id_seq');
SELECT pg_catalog.setval('public.pick_up_point_id_seq', (SELECT MAX(id) FROM public.pick_up_point), true);

CREATE SEQUENCE public.orders_id_seq;
ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;
ALTER TABLE public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq');
SELECT pg_catalog.setval('public.orders_id_seq', (SELECT MAX(id) FROM public.orders), true);

CREATE SEQUENCE public.order_items_id_seq;
ALTER SEQUENCE public.order_items_id_seq OWNED BY public.order_items.id;
ALTER TABLE public.order_items ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq');
SELECT pg_catalog.setval('public.order_items_id_seq', (SELECT MAX(id) FROM public.order_items), true);

--
-- PostgreSQL database dump complete
--