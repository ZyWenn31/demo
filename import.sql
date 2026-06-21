--
-- PostgreSQL database dump
--

-- Dumped from database version 13.16
-- Dumped by pg_dump version 16.4

-- Started on 2026-06-22 00:43:39

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 4 (class 2615 OID 2200)
-- Name: public; Type: SCHEMA; Schema: -; Owner: postgres
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 200 (class 1259 OID 41347)
-- Name: item; Type: TABLE; Schema: public; Owner: postgres
--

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
    photo character varying NOT NULL
);


ALTER TABLE public.item OWNER TO postgres;

--
-- TOC entry 205 (class 1259 OID 41404)
-- Name: item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.item_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.item_id_seq OWNER TO postgres;

--
-- TOC entry 3043 (class 0 OID 0)
-- Dependencies: 205
-- Name: item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.item_id_seq OWNED BY public.item.id;


--
-- TOC entry 204 (class 1259 OID 41389)
-- Name: order_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_items (
    id integer NOT NULL,
    item_id integer,
    items_count integer NOT NULL,
    orders_id integer
);


ALTER TABLE public.order_items OWNER TO postgres;

--
-- TOC entry 209 (class 1259 OID 41416)
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_items_id_seq OWNER TO postgres;

--
-- TOC entry 3044 (class 0 OID 0)
-- Dependencies: 209
-- Name: order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_items_id_seq OWNED BY public.order_items.id;


--
-- TOC entry 203 (class 1259 OID 41371)
-- Name: orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.orders (
    id integer NOT NULL,
    order_date date NOT NULL,
    delivery_date date NOT NULL,
    pick_up_id integer,
    client_id integer,
    code integer NOT NULL,
    status character varying NOT NULL
);


ALTER TABLE public.orders OWNER TO postgres;

--
-- TOC entry 208 (class 1259 OID 41413)
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.orders_id_seq OWNER TO postgres;

--
-- TOC entry 3045 (class 0 OID 0)
-- Dependencies: 208
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;


--
-- TOC entry 202 (class 1259 OID 41363)
-- Name: pick_up_point; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pick_up_point (
    id integer NOT NULL,
    idx character varying NOT NULL,
    city character varying NOT NULL,
    street character varying NOT NULL,
    home_number integer NOT NULL
);


ALTER TABLE public.pick_up_point OWNER TO postgres;

--
-- TOC entry 207 (class 1259 OID 41410)
-- Name: pick_up_point_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pick_up_point_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pick_up_point_id_seq OWNER TO postgres;

--
-- TOC entry 3046 (class 0 OID 0)
-- Dependencies: 207
-- Name: pick_up_point_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pick_up_point_id_seq OWNED BY public.pick_up_point.id;


--
-- TOC entry 201 (class 1259 OID 41355)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    user_role character varying NOT NULL,
    full_name character varying NOT NULL,
    login character varying NOT NULL,
    user_password character varying NOT NULL
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 206 (class 1259 OID 41407)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO postgres;

--
-- TOC entry 3047 (class 0 OID 0)
-- Dependencies: 206
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 2878 (class 2604 OID 41406)
-- Name: item id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item ALTER COLUMN id SET DEFAULT nextval('public.item_id_seq'::regclass);


--
-- TOC entry 2882 (class 2604 OID 41418)
-- Name: order_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq'::regclass);


--
-- TOC entry 2881 (class 2604 OID 41415)
-- Name: orders id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- TOC entry 2880 (class 2604 OID 41412)
-- Name: pick_up_point id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pick_up_point ALTER COLUMN id SET DEFAULT nextval('public.pick_up_point_id_seq'::regclass);


--
-- TOC entry 2879 (class 2604 OID 41409)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 3027 (class 0 OID 41347)
-- Dependencies: 200
-- Data for Name: item; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.item VALUES (1, 'А112Т4', 'Прихожая Фаворит 1 1420х2056х352ммм Дуб Делано/Цемент Светлый SV-М 1 шт', 'шт.', 9577, 'Стройландия', 'SVМЕБЕЛЬ', 'Прихожая', 10, 0, 'Удивительно функциональная и практичная прихожая Фаворит 1, обладая характерными чертами Скандинавского стиля, выглядит эффектно и способна задать тон интерьеру дома, встречая вас и ваших гостей.', '1.jpg');
INSERT INTO public.item VALUES (2, 'G843H5', 'Прихожая в коридор Твист с зеркалом мебель со шкафами, 120х37х202 см', 'шт.', 8803, 'Стройландия', 'Мебелони', 'Прихожая', 25, 9, 'Этот стеллаж со шкафом в прихожую комнату станет отличным элементом для вашего интерьера. Мебель для дома обеспечивает удобное хранение перчаток, шапок, зонтов, сумок и других аксессуаров.', '2.jpg');
INSERT INTO public.item VALUES (3, 'D325D4', 'Угловой диван Кромма Инвуд Лайт, серый двухместный диван, Velutto 32', 'шт.', 29125, 'Кромма', 'Инвуд', 'Диван', 5, 12, 'Угловой диван Инвуд Лайт 2 - стильный и комфортный диван подойдет для комнаты любого размера.', '3.jpg');
INSERT INTO public.item VALUES (4, 'S432T5', 'Обувница RIDBERG, с вешалкой, стальная, 170x60x26 см, 5 полок, вместимость до 15 пар', 'шт.', 885, 'Кромма', 'RIDBERG', 'Обувница', 15, 15, 'Обувница Ridberg с 5 полками и вешалкой - идеальное решение для организации хранения обуви в прихожей или гардеробной.', '4.jpg');
INSERT INTO public.item VALUES (5, 'F325D4', 'Диван, Прямой диван, Диван-кровать Сити темно-коричневый. Квест-33', 'шт.', 14322, 'ЗолотоеРуно', 'Инвуд', 'Диван', 18, 3, 'Прямой диван-кровать Сити - это современное и функциональное решение для вашего дома.', '5.jpg');
INSERT INTO public.item VALUES (6, 'G432G6', 'Пуф трансформер кровать раскладушка светло-коричневый велюр', 'шт.', 6149, 'KRYLOVMANUFACTURA', 'Инвуд', 'Пуф', 22, 3, 'Пуф трансформер 5в1 представляет собой уникальное сочетание функций, выступая в качестве пуфика, столика, кресла, шезлонга и дополнительного спального места.', '6.jpg');
INSERT INTO public.item VALUES (7, 'H542F5', 'Диван, Прямой диван, диван кровать, Рио симпл механизм Пантограф. Симпл-16', 'шт.', 20708, 'ЗолотоеРуно', 'Инвуд', 'Диван', 4, 5, 'Диван Рио симпл от "Золотое Руно" - это сочетание комфорта, функциональности и стильного дизайна.', '7.jpg');
INSERT INTO public.item VALUES (8, 'C346F5', 'Полка настенная ромб Лофт, черная, 40 см', 'шт.', 2843, 'KRYLOVMANUFACTURA', 'RIDBERG', 'Полка', 5, 4, 'Полочки для цветов в стиле лофт. Подойдут как для цветов, так и в качестве декоративного элемента. Полки подойдут для дома, офиса, кафе, ресторана.', '8.jpg');
INSERT INTO public.item VALUES (9, 'F256G6', 'Стулья для кухни', 'шт.', 4760, 'KRYLOVMANUFACTURA', 'RIDBERG', 'Стул', 6, 2, 'Набор из четырех стульев в лофт-дизайне станет любимой мебелью для отдыха и подойдет для взрослых и детей.', '9.jpg');
INSERT INTO public.item VALUES (10, 'J532V5', 'Магнитная полка, для холодильника, металл, 3шт, универсальная, чёрная', 'шт.', 1387, 'KRYLOVMANUFACTURA', 'RIDBERG', 'Полка', 8, 6, 'Магнитная полка для холодильника - это удобный и практичный аксессуар, который поможет организовать пространство в вашем доме.', '10.jpg');


--
-- TOC entry 3031 (class 0 OID 41389)
-- Dependencies: 204
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.order_items VALUES (1, 1, 2, 1);
INSERT INTO public.order_items VALUES (2, 2, 1, 2);
INSERT INTO public.order_items VALUES (3, 3, 10, 3);
INSERT INTO public.order_items VALUES (4, 5, 5, 4);
INSERT INTO public.order_items VALUES (5, 6, 20, 5);
INSERT INTO public.order_items VALUES (6, 1, 2, 6);
INSERT INTO public.order_items VALUES (7, 2, 1, 7);
INSERT INTO public.order_items VALUES (8, 3, 10, 8);
INSERT INTO public.order_items VALUES (9, 5, 5, 9);
INSERT INTO public.order_items VALUES (10, 6, 20, 10);
INSERT INTO public.order_items VALUES (11, 2, 2, 1);
INSERT INTO public.order_items VALUES (12, 1, 1, 2);
INSERT INTO public.order_items VALUES (13, 4, 10, 3);
INSERT INTO public.order_items VALUES (14, 3, 4, 4);
INSERT INTO public.order_items VALUES (15, 7, 20, 5);
INSERT INTO public.order_items VALUES (16, 2, 2, 6);
INSERT INTO public.order_items VALUES (17, 1, 1, 7);
INSERT INTO public.order_items VALUES (18, 4, 10, 8);
INSERT INTO public.order_items VALUES (19, 3, 4, 9);
INSERT INTO public.order_items VALUES (20, 7, 20, 10);


--
-- TOC entry 3030 (class 0 OID 41371)
-- Dependencies: 203
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.orders VALUES (1, '2024-02-27', '2024-04-20', 1, 7, 901, 'Новый ');
INSERT INTO public.orders VALUES (2, '2024-09-28', '2024-04-21', 11, 8, 902, 'Новый ');
INSERT INTO public.orders VALUES (3, '2024-03-21', '2024-04-22', 2, 9, 903, 'Новый ');
INSERT INTO public.orders VALUES (4, '2024-02-20', '2024-04-23', 11, 10, 904, 'Завершен');
INSERT INTO public.orders VALUES (5, '2024-03-17', '2024-04-24', 2, 7, 905, 'Завершен');
INSERT INTO public.orders VALUES (6, '2024-03-01', '2024-04-25', 15, 8, 906, 'Завершен');
INSERT INTO public.orders VALUES (7, '2024-03-01', '2024-04-26', 3, 9, 907, 'Завершен');
INSERT INTO public.orders VALUES (8, '2024-03-31', '2024-04-27', 19, 10, 908, 'Новый ');
INSERT INTO public.orders VALUES (9, '2024-04-02', '2024-04-28', 5, 9, 909, 'Новый ');
INSERT INTO public.orders VALUES (10, '2024-04-03', '2024-04-29', 19, 10, 910, 'Новый ');


--
-- TOC entry 3029 (class 0 OID 41363)
-- Dependencies: 202
-- Data for Name: pick_up_point; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.pick_up_point VALUES (1, '420151', 'г. Лесной', 'ул. Вишневая', 32);
INSERT INTO public.pick_up_point VALUES (2, '125061', 'г. Лесной', 'ул. Подгорная', 8);
INSERT INTO public.pick_up_point VALUES (3, '630370', 'г. Лесной', 'ул. Шоссейная', 24);
INSERT INTO public.pick_up_point VALUES (4, '400562', 'г. Лесной', 'ул. Зеленая', 32);
INSERT INTO public.pick_up_point VALUES (5, '614510', 'г. Лесной', 'ул. Маяковского', 47);
INSERT INTO public.pick_up_point VALUES (6, '410542', 'г. Лесной', 'ул. Светлая', 46);
INSERT INTO public.pick_up_point VALUES (7, '620839', 'г. Лесной', 'ул. Цветочная', 8);
INSERT INTO public.pick_up_point VALUES (8, '443890', 'г. Лесной', 'ул. Коммунистическая', 1);
INSERT INTO public.pick_up_point VALUES (9, '603379', 'г. Лесной', 'ул. Спортивная', 46);
INSERT INTO public.pick_up_point VALUES (10, '603721', 'г. Лесной', 'ул. Гоголя', 41);
INSERT INTO public.pick_up_point VALUES (11, '410172', 'г. Лесной', 'ул. Северная', 13);
INSERT INTO public.pick_up_point VALUES (12, '614611', 'г. Лесной', 'ул. Молодежная', 50);
INSERT INTO public.pick_up_point VALUES (13, '454311', 'г. Лесной', 'ул. Новая', 19);
INSERT INTO public.pick_up_point VALUES (14, '660007', 'г. Лесной', 'ул. Октябрьская', 19);
INSERT INTO public.pick_up_point VALUES (15, '603036', 'г. Лесной', 'ул. Садовая', 4);
INSERT INTO public.pick_up_point VALUES (16, '394060', 'г. Лесной', 'ул. Фрунзе', 43);
INSERT INTO public.pick_up_point VALUES (17, '410661', 'г. Лесной', 'ул. Школьная', 50);
INSERT INTO public.pick_up_point VALUES (18, '625590', 'г. Лесной', 'ул. Коммунистическая', 20);
INSERT INTO public.pick_up_point VALUES (19, '625683', 'г. Лесной', 'ул. 8 Марта', 5);
INSERT INTO public.pick_up_point VALUES (20, '450983', 'г. Лесной', 'ул. Комсомольская', 26);
INSERT INTO public.pick_up_point VALUES (21, '394782', 'г. Лесной', 'ул. Чехова', 3);
INSERT INTO public.pick_up_point VALUES (22, '603002', 'г. Лесной', 'ул. Дзержинского', 28);
INSERT INTO public.pick_up_point VALUES (23, '450558', 'г. Лесной', 'ул. Набережная', 30);
INSERT INTO public.pick_up_point VALUES (24, '344288', 'г. Лесной', 'ул. Чехова', 1);
INSERT INTO public.pick_up_point VALUES (25, '614164', 'г. Лесной', 'ул. Степная', 30);
INSERT INTO public.pick_up_point VALUES (26, '394242', 'г. Лесной', 'ул. Коммунистическая', 43);
INSERT INTO public.pick_up_point VALUES (27, '660540', 'г. Лесной', 'ул. Солнечная', 25);
INSERT INTO public.pick_up_point VALUES (28, '125837', 'г. Лесной', 'ул. Шоссейная', 40);
INSERT INTO public.pick_up_point VALUES (29, '125703', 'г. Лесной', 'ул. Партизанская', 49);
INSERT INTO public.pick_up_point VALUES (30, '625283', 'г. Лесной', 'ул. Победы', 46);
INSERT INTO public.pick_up_point VALUES (31, '614753', 'г. Лесной', 'ул. Полевая', 35);
INSERT INTO public.pick_up_point VALUES (32, '426030', 'г. Лесной', 'ул. Маяковского', 44);
INSERT INTO public.pick_up_point VALUES (33, '450375', 'г. Лесной', 'ул. Клубная', 44);
INSERT INTO public.pick_up_point VALUES (34, '625560', 'г. Лесной', 'ул. Некрасова', 12);
INSERT INTO public.pick_up_point VALUES (35, '630201', 'г. Лесной', 'ул. Комсомольская', 17);
INSERT INTO public.pick_up_point VALUES (36, '190949', 'г. Лесной', 'ул. Мичурина', 26);


--
-- TOC entry 3028 (class 0 OID 41355)
-- Dependencies: 201
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.users VALUES (1, 'Администратор', 'Никифорова Анна Семеновна', '94d5ous@gmail.com', 'uzWC67');
INSERT INTO public.users VALUES (2, 'Администратор', 'Стелина Евгения Петровна', 'uth4iz@mail.com', '2L6KZG');
INSERT INTO public.users VALUES (3, 'Администратор', 'Никифорова Весения Николаевна', '5d4zbu@tutanota.com', 'rwVDh9');
INSERT INTO public.users VALUES (4, 'Менеджер', 'Сазонов Руслан Германович', 'ptec8ym@yahoo.com', 'LdNyos');
INSERT INTO public.users VALUES (5, 'Менеджер', 'Одинцов Серафим Артёмович', '1qz4kw@mail.com', 'gynQMT');
INSERT INTO public.users VALUES (6, 'Менеджер', 'Старикова Елена Павловна', '4np6se@mail.com', 'AtnDjr');
INSERT INTO public.users VALUES (7, 'Авторизированный клиент', 'Степанов Михаил Артёмович', 'yzls62@outlook.com', 'JlFRCZ');
INSERT INTO public.users VALUES (8, 'Авторизированный клиент', 'Михайлюк Анна Вячеславовна', '1diph5e@tutanota.com', '8ntwUp');
INSERT INTO public.users VALUES (9, 'Авторизированный клиент', 'Ситдикова Елена Анатольевна', 'tjde7c@yahoo.com', 'YOyhfR');
INSERT INTO public.users VALUES (10, 'Авторизированный клиент', 'Ворсин Петр Евгеньевич', 'wpmrc3do@tutanota.com', 'RSbvHv');


--
-- TOC entry 3048 (class 0 OID 0)
-- Dependencies: 205
-- Name: item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.item_id_seq', 11, true);


--
-- TOC entry 3049 (class 0 OID 0)
-- Dependencies: 209
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_items_id_seq', 20, true);


--
-- TOC entry 3050 (class 0 OID 0)
-- Dependencies: 208
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.orders_id_seq', 11, true);


--
-- TOC entry 3051 (class 0 OID 0)
-- Dependencies: 207
-- Name: pick_up_point_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pick_up_point_id_seq', 36, true);


--
-- TOC entry 3052 (class 0 OID 0)
-- Dependencies: 206
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 10, true);


--
-- TOC entry 2884 (class 2606 OID 41354)
-- Name: item item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item
    ADD CONSTRAINT item_pkey PRIMARY KEY (id);


--
-- TOC entry 2892 (class 2606 OID 41393)
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- TOC entry 2890 (class 2606 OID 41378)
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- TOC entry 2888 (class 2606 OID 41370)
-- Name: pick_up_point pick_up_point_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pick_up_point
    ADD CONSTRAINT pick_up_point_pkey PRIMARY KEY (id);


--
-- TOC entry 2886 (class 2606 OID 41362)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 2895 (class 2606 OID 41394)
-- Name: order_items order_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item(id);


--
-- TOC entry 2896 (class 2606 OID 41399)
-- Name: order_items order_items_orders_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_orders_id_fkey FOREIGN KEY (orders_id) REFERENCES public.orders(id);


--
-- TOC entry 2893 (class 2606 OID 41384)
-- Name: orders orders_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.users(id);


--
-- TOC entry 2894 (class 2606 OID 41379)
-- Name: orders orders_pick_up_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pick_up_id_fkey FOREIGN KEY (pick_up_id) REFERENCES public.pick_up_point(id);


--
-- TOC entry 3042 (class 0 OID 0)
-- Dependencies: 4
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: postgres
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;
GRANT ALL ON SCHEMA public TO PUBLIC;


-- Completed on 2026-06-22 00:43:39

--
-- PostgreSQL database dump complete
--

