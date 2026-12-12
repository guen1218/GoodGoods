-- ================================================================================
-- GoodGoods (굿즈 판매 사이트) Oracle DB 스키마 및 유명 굿즈 시드 데이터 스크립트
-- 대상 DBMS : Oracle AI Database 26ai Free (jdbc:oracle:thin:@localhost:1521/FREE)
-- 요구사항  : DATA-001, DATA-002 (11개 테이블, 제약조건, 시퀀스, 12종 유명 굿즈 및 리뷰 시드)
-- ================================================================================

/* 기존 테이블·시퀀스를 초기화하고 새로 적재할 경우 아래 DROP 구문의 주석을 해제하여 실행하세요.
DROP TABLE EVENTS CASCADE CONSTRAINTS;
DROP TABLE REVIEWS CASCADE CONSTRAINTS;
DROP TABLE ORDER_ITEMS CASCADE CONSTRAINTS;
DROP TABLE ORDERS CASCADE CONSTRAINTS;
DROP TABLE CART CASCADE CONSTRAINTS;
DROP TABLE WISHLIST CASCADE CONSTRAINTS;
DROP TABLE GOODS_SUB_TAGS CASCADE CONSTRAINTS;
DROP TABLE GOODS CASCADE CONSTRAINTS;
DROP TABLE USER_BLOCKED_TAGS CASCADE CONSTRAINTS;
DROP TABLE SUB_TAGS CASCADE CONSTRAINTS;
DROP TABLE MAIN_TAGS CASCADE CONSTRAINTS;
DROP TABLE USERS CASCADE CONSTRAINTS;

DROP SEQUENCE seq_events_id;
DROP SEQUENCE seq_reviews_id;
DROP SEQUENCE seq_order_items_id;
DROP SEQUENCE seq_orders_id;
DROP SEQUENCE seq_cart_id;
DROP SEQUENCE seq_goods_id;
DROP SEQUENCE seq_sub_tags_id;
DROP SEQUENCE seq_main_tags_id;
DROP SEQUENCE seq_users_id;
*/

-- ================================================================================
-- 1. 시퀀스 생성
-- ================================================================================
CREATE SEQUENCE seq_users_id NOCACHE;
CREATE SEQUENCE seq_main_tags_id NOCACHE;
CREATE SEQUENCE seq_sub_tags_id NOCACHE;
CREATE SEQUENCE seq_goods_id NOCACHE;
CREATE SEQUENCE seq_cart_id NOCACHE;
CREATE SEQUENCE seq_orders_id NOCACHE;
CREATE SEQUENCE seq_order_items_id NOCACHE;
CREATE SEQUENCE seq_reviews_id NOCACHE;
CREATE SEQUENCE seq_events_id NOCACHE;

-- ================================================================================
-- 2. 테이블 생성 (총 12개 테이블)
-- ================================================================================

-- (1) 회원 테이블 (USERS)
CREATE TABLE USERS (
      user_id       NUMBER(10)      PRIMARY KEY
    , login_id      VARCHAR2(50)    NOT NULL UNIQUE
    , password      VARCHAR2(200)   NOT NULL
    , salt          VARCHAR2(100)   NOT NULL
    , nickname      VARCHAR2(100)   NOT NULL
    , email         VARCHAR2(150)   NOT NULL
    , phone         VARCHAR2(30)    NOT NULL
    , address       VARCHAR2(500)   NOT NULL
    , role          VARCHAR2(20)    DEFAULT 'USER' NOT NULL
                    CONSTRAINT chk_users_role CHECK (role IN ('USER', 'ADMIN'))
    , status        VARCHAR2(20)    DEFAULT 'ACTIVE' NOT NULL
                    CONSTRAINT chk_users_status CHECK (status IN ('ACTIVE', 'SUSPENDED', 'WITHDRAWN'))
    , reg_date      DATE            DEFAULT SYSDATE NOT NULL
);

-- (2) 대표태그 마스터 테이블 (MAIN_TAGS : 핵심 컨셉/장르)
CREATE TABLE MAIN_TAGS (
      main_tag_id   NUMBER(10)      PRIMARY KEY
    , tag_name      VARCHAR2(100)   NOT NULL UNIQUE
    , use_yn        CHAR(1)         DEFAULT 'Y' NOT NULL
                    CONSTRAINT chk_main_tags_use CHECK (use_yn IN ('Y', 'N'))
    , reg_date      DATE            DEFAULT SYSDATE NOT NULL
);

-- (3) 서브태그 마스터 테이블 (SUB_TAGS : 품목/속성)
CREATE TABLE SUB_TAGS (
      sub_tag_id    NUMBER(10)      PRIMARY KEY
    , tag_name      VARCHAR2(100)   NOT NULL UNIQUE
    , use_yn        CHAR(1)         DEFAULT 'Y' NOT NULL
                    CONSTRAINT chk_sub_tags_use CHECK (use_yn IN ('Y', 'N'))
    , reg_date      DATE            DEFAULT SYSDATE NOT NULL
);

-- (4) 사용자 비선호 대표태그 차단 테이블 (USER_BLOCKED_TAGS)
CREATE TABLE USER_BLOCKED_TAGS (
      user_id       NUMBER(10)      NOT NULL
    , main_tag_id   NUMBER(10)      NOT NULL
    , reg_date      DATE            DEFAULT SYSDATE NOT NULL
    , CONSTRAINT pk_user_blocked_tags PRIMARY KEY (user_id, main_tag_id)
    , CONSTRAINT fk_ubt_user FOREIGN KEY (user_id) REFERENCES USERS(user_id)
    , CONSTRAINT fk_ubt_main_tag FOREIGN KEY (main_tag_id) REFERENCES MAIN_TAGS(main_tag_id)
);

-- (5) 굿즈 상품 테이블 (GOODS)
CREATE TABLE GOODS (
      goods_id          NUMBER(10)      PRIMARY KEY
    , seller_id         NUMBER(10)      NOT NULL
    , main_tag_id       NUMBER(10)      NOT NULL
    , goods_name        VARCHAR2(300)   NOT NULL
    , description       VARCHAR2(4000)  NOT NULL
    , price             NUMBER(10)      NOT NULL
                        CONSTRAINT chk_goods_price CHECK (price >= 0)
    , stock             NUMBER(10)      DEFAULT 0 NOT NULL
                        CONSTRAINT chk_goods_stock CHECK (stock >= 0)
    , image_path        VARCHAR2(500)
    , orig_image_name   VARCHAR2(300)
    , status            VARCHAR2(20)    DEFAULT 'ON_SALE' NOT NULL
                        CONSTRAINT chk_goods_status CHECK (status IN ('ON_SALE', 'STOPPED', 'BLIND'))
    , view_cnt          NUMBER(10)      DEFAULT 0 NOT NULL
    , reg_date          DATE            DEFAULT SYSDATE NOT NULL
    , CONSTRAINT fk_goods_seller FOREIGN KEY (seller_id) REFERENCES USERS(user_id)
    , CONSTRAINT fk_goods_main_tag FOREIGN KEY (main_tag_id) REFERENCES MAIN_TAGS(main_tag_id)
);

-- (6) 굿즈-서브태그 다중 매핑 테이블 (GOODS_SUB_TAGS)
CREATE TABLE GOODS_SUB_TAGS (
      goods_id      NUMBER(10)      NOT NULL
    , sub_tag_id    NUMBER(10)      NOT NULL
    , CONSTRAINT pk_goods_sub_tags PRIMARY KEY (goods_id, sub_tag_id)
    , CONSTRAINT fk_gst_goods FOREIGN KEY (goods_id) REFERENCES GOODS(goods_id) ON DELETE CASCADE
    , CONSTRAINT fk_gst_sub_tag FOREIGN KEY (sub_tag_id) REFERENCES SUB_TAGS(sub_tag_id)
);

-- (7) 찜하기(위시리스트) 테이블 (WISHLIST)
CREATE TABLE WISHLIST (
      user_id       NUMBER(10)      NOT NULL
    , goods_id      NUMBER(10)      NOT NULL
    , reg_date      DATE            DEFAULT SYSDATE NOT NULL
    , CONSTRAINT pk_wishlist PRIMARY KEY (user_id, goods_id)
    , CONSTRAINT fk_wish_user FOREIGN KEY (user_id) REFERENCES USERS(user_id)
    , CONSTRAINT fk_wish_goods FOREIGN KEY (goods_id) REFERENCES GOODS(goods_id) ON DELETE CASCADE
);

-- (8) 장바구니 테이블 (CART)
CREATE TABLE CART (
      cart_id       NUMBER(10)      PRIMARY KEY
    , user_id       NUMBER(10)      NOT NULL
    , goods_id      NUMBER(10)      NOT NULL
    , quantity      NUMBER(5)       DEFAULT 1 NOT NULL
                    CONSTRAINT chk_cart_qty CHECK (quantity >= 1)
    , reg_date      DATE            DEFAULT SYSDATE NOT NULL
    , CONSTRAINT uq_cart_user_goods UNIQUE (user_id, goods_id)
    , CONSTRAINT fk_cart_user FOREIGN KEY (user_id) REFERENCES USERS(user_id)
    , CONSTRAINT fk_cart_goods FOREIGN KEY (goods_id) REFERENCES GOODS(goods_id) ON DELETE CASCADE
);

-- (9) 주문 마스터 테이블 (ORDERS)
CREATE TABLE ORDERS (
      order_id          NUMBER(10)      PRIMARY KEY
    , buyer_id          NUMBER(10)      NOT NULL
    , receiver_name     VARCHAR2(100)   NOT NULL
    , receiver_phone    VARCHAR2(30)    NOT NULL
    , delivery_address  VARCHAR2(500)   NOT NULL
    , delivery_memo     VARCHAR2(300)
    , total_amount      NUMBER(12)      NOT NULL
                        CONSTRAINT chk_orders_amount CHECK (total_amount >= 0)
    , order_status      VARCHAR2(20)    DEFAULT 'ACTIVE' NOT NULL
                        CONSTRAINT chk_orders_status CHECK (order_status IN ('ACTIVE', 'CANCELLED'))
    , order_date        DATE            DEFAULT SYSDATE NOT NULL
    , CONSTRAINT fk_orders_buyer FOREIGN KEY (buyer_id) REFERENCES USERS(user_id)
);

-- (10) 주문 상세 항목 테이블 (ORDER_ITEMS)
CREATE TABLE ORDER_ITEMS (
      order_item_id NUMBER(10)      PRIMARY KEY
    , order_id      NUMBER(10)      NOT NULL
    , goods_id      NUMBER(10)      NOT NULL
    , seller_id     NUMBER(10)      NOT NULL
    , quantity      NUMBER(5)       NOT NULL
                    CONSTRAINT chk_order_items_qty CHECK (quantity >= 1)
    , unit_price    NUMBER(10)      NOT NULL
                    CONSTRAINT chk_order_items_price CHECK (unit_price >= 0)
    , item_status   VARCHAR2(20)    DEFAULT 'PAID' NOT NULL
                    CONSTRAINT chk_order_items_status CHECK (item_status IN ('PAID', 'PREPARING', 'SHIPPING', 'DELIVERED', 'CANCELLED'))
    , reg_date      DATE            DEFAULT SYSDATE NOT NULL
    , CONSTRAINT fk_oi_order FOREIGN KEY (order_id) REFERENCES ORDERS(order_id)
    , CONSTRAINT fk_oi_goods FOREIGN KEY (goods_id) REFERENCES GOODS(goods_id)
    , CONSTRAINT fk_oi_seller FOREIGN KEY (seller_id) REFERENCES USERS(user_id)
);

-- (11) 구매 확정 리뷰 테이블 (REVIEWS)
CREATE TABLE REVIEWS (
      review_id     NUMBER(10)      PRIMARY KEY
    , order_item_id NUMBER(10)      NOT NULL UNIQUE
    , goods_id      NUMBER(10)      NOT NULL
    , writer_id     NUMBER(10)      NOT NULL
    , rating        NUMBER(1)       NOT NULL
                    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5)
    , content       VARCHAR2(2000)  NOT NULL
    , reg_date      DATE            DEFAULT SYSDATE NOT NULL
    , CONSTRAINT fk_rev_order_item FOREIGN KEY (order_item_id) REFERENCES ORDER_ITEMS(order_item_id)
    , CONSTRAINT fk_rev_goods FOREIGN KEY (goods_id) REFERENCES GOODS(goods_id)
    , CONSTRAINT fk_rev_writer FOREIGN KEY (writer_id) REFERENCES USERS(user_id)
);

-- (12) 사이트 이벤트·기획전 테이블 (EVENTS)
CREATE TABLE EVENTS (
      event_id        NUMBER(10)      PRIMARY KEY
    , title           VARCHAR2(200)   NOT NULL
    , subtitle        VARCHAR2(400)   NOT NULL
    , badge_text      VARCHAR2(60)    DEFAULT 'SPECIAL EVENT' NOT NULL
    , content         VARCHAR2(4000)  NOT NULL
    , banner_image    VARCHAR2(500)
    , main_tag_id     NUMBER(10)
    , period_text     VARCHAR2(120)   NOT NULL
    , status          VARCHAR2(20)    DEFAULT 'ACTIVE' NOT NULL
                      CONSTRAINT chk_events_status CHECK (status IN ('ACTIVE', 'ENDED'))
    , view_cnt        NUMBER(10)      DEFAULT 0 NOT NULL
    , reg_date        DATE            DEFAULT SYSDATE NOT NULL
    , CONSTRAINT fk_events_main_tag FOREIGN KEY (main_tag_id) REFERENCES MAIN_TAGS(main_tag_id)
);

-- 조회 성능 향상을 위한 인덱스
CREATE INDEX idx_goods_main_status ON GOODS(main_tag_id, status);
CREATE INDEX idx_goods_seller ON GOODS(seller_id);
CREATE INDEX idx_oi_order ON ORDER_ITEMS(order_id);
CREATE INDEX idx_oi_seller ON ORDER_ITEMS(seller_id);
CREATE INDEX idx_rev_goods ON REVIEWS(goods_id);

-- ================================================================================
-- 3. 초기 회원 및 태그 마스터 데이터
-- ================================================================================
-- 테스트 계정 비밀번호 안내 (SHA-256 + Salt 암호화 적용):
--   관리자 : admin  / admin1234 (닉네임: 시스템관리자)
--   회원1  : user01 / user1234  (닉네임: 별빛공방)
--   회원2  : user02 / user1234  (닉네임: 덕질러버)
--   회원3  : user03 / user1234  (닉네임: 팝업콜렉터)

INSERT INTO USERS (user_id, login_id, password, salt, nickname, email, phone, address, role, status)
VALUES (seq_users_id.NEXTVAL, 'admin', '776e1a6f0818aa5c335fd30a263fe33dd786421424a36d75fdaca4347483b970', 'gg_salt_admin_2026', '시스템관리자', 'admin@goodgoods.kr', '010-0000-0000', '서울특별시 금천구 가산디지털1로 1', 'ADMIN', 'ACTIVE');

INSERT INTO USERS (user_id, login_id, password, salt, nickname, email, phone, address, role, status)
VALUES (seq_users_id.NEXTVAL, 'user01', '02298b6a49ccfc7bf8faaa3ec692fde0393dca9a7a9c587fbe5fdbe6dfe11ff0', 'gg_salt_user01_2026', '별빛공방', 'star@goodgoods.kr', '010-1111-2222', '서울특별시 마포구 양화로 160 홍대크리에이터타운 3층', 'USER', 'ACTIVE');

INSERT INTO USERS (user_id, login_id, password, salt, nickname, email, phone, address, role, status)
VALUES (seq_users_id.NEXTVAL, 'user02', 'd565a8fa9cc480ee628026ec75bb311cad6e1eb42661f695d58ec2f2450e534f', 'gg_salt_user02_2026', '덕질러버', 'lover@goodgoods.kr', '010-3333-4444', '경기도 성남시 분당구 판교역로 235', 'USER', 'ACTIVE');

INSERT INTO USERS (user_id, login_id, password, salt, nickname, email, phone, address, role, status)
VALUES (seq_users_id.NEXTVAL, 'user03', '11d9595c1530ac2add1940e5a5723bc1b6502db2146e561b6d47e28b6a351ebc', 'gg_salt_user03_2026', '팝업콜렉터', 'collector@goodgoods.kr', '010-5555-7777', '서울특별시 성동구 연무장길 45 성수스튜디오', 'USER', 'ACTIVE');

-- 대표태그 마스터 (1:애니메이션, 2:게임, 3:아이돌, 4:웹툰, 5:버튜버, 6:오리지널창작)
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '애니메이션', 'Y');
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '게임', 'Y');
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '아이돌', 'Y');
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '웹툰', 'Y');
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '버튜버', 'Y');
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '오리지널창작', 'Y');

-- 서브태그 마스터 (1:아크릴스탠드, 2:키링, 3:캔뱃지, 4:포토카드, 5:스티커, 6:인형/봉제, 7:포스터/엽서, 8:파우치/패브릭)
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '아크릴스탠드', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '키링', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '캔뱃지', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '포토카드', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '스티커', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '인형/봉제', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '포스터/엽서', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '파우치/패브릭', 'Y');

-- ================================================================================
-- 4. 실제 유명 인기 굿즈 레퍼런스 12종 시드 데이터 (이미지 번들 포함)
-- ================================================================================

-- [1] 애니메이션 | 장송의 프리렌 아크릴스탠드
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 2, 1, '[장송의 프리렌] 프리렌 & 페른 마법진 디오라마 아크릴스탠드',
'애니메이션 <장송의 프리렌>의 프리렌과 페른 파티를 입체적으로 연출한 양면 클리어 아크릴스탠드입니다.
푸른 마법진 그래픽이 인쇄된 반투명 발판에 캐릭터 파츠 2종을 함께 꽂아 전시할 수 있으며, 고해상도 UV 양면 인쇄로 긁힘 없이 선명합니다.
- 규격: 캐릭터 높이 약 145mm / 마법진 베이스 지름 95mm (두께 3mm)', 18500, 30, '/upload/goods_01.jpg', 'frieren_fern_standee.jpg', 'ON_SALE', 84);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (1, 1);

-- [2] 애니메이션 | 주술회전 고죠 사토루 10cm 누이구루미 키링
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 4, 1, '[주술회전] 고죠 사토루 선글라스 10cm 누이구루미 마스코트 키링',
'한 손에 쏙 들어오는 10cm 사이즈의 고죠 사토루 누이구루미 봉제 마스코트 키링입니다.
탈부착 가능한 미니 원형 선글라스 디테일과 부드러운 극세사 원단 자수로 제작되었으며, 상단 실버 볼체인으로 백팩이나 파우치에 간편하게 달 수 있습니다.
- 구성: 10cm 본체 + 실버 볼체인 (개별 OPP 패키징)', 16000, 20, '/upload/goods_02.jpg', 'gojo_nui_keyring.jpg', 'ON_SALE', 112);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (2, 2);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (2, 6);

-- [3] 애니메이션 | 하이큐 쓰레기장의 결전 홀로그램 캔뱃지 & 엽서 세트
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 3, 1, '[하이큐!!] 쓰레기장의 결전 홀로그램 캔뱃지 & 일러스트 엽서 세트',
'극장판 <하이큐!! 쓰레기장의 결전> 카라스노 vs 네코마 명장면 모티프로 제작한 레인보우 홀로그램 58mm 캔뱃지 3종과 고평량 랑데뷰 일러스트 엽서 2매 세트입니다.
빛 각도에 따라 영롱하게 반짝이는 깨진 유리 홀로그램 코팅이 적용되어 이타백(통가방) 꾸미기에 최적입니다.', 12500, 45, '/upload/goods_03.jpg', 'haikyu_badge_postcard.jpg', 'ON_SALE', 67);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (3, 3);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (3, 7);

-- [4] 게임 | 블루 아카이브 아로나 아크릴 디오라마 & 고래 키링
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 2, 2, '[블루 아카이브] 샬레 아로나 스카이 아크릴 디오라마 & 고래 키링',
'싯딤의 상자 메인 OS 아로나의 청량한 하늘 아치 배경을 3단 레이어드로 구현한 입체 아크릴 디오라마 스탠드와 미니 고래 참 아크릴 키링 스페셜 세트입니다.
책상 위 데스크테리어 포인트로 전시하기 좋으며 보호 필름을 제거하면 유리처럼 투명한 광택을 감상할 수 있습니다.', 22000, 18, '/upload/goods_04.jpg', 'bluearchive_arona_diorama.jpg', 'ON_SALE', 95);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (4, 1);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (4, 2);

-- [5] 게임 | 원신 원소 슬라임 모찌 봉제 파우치
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 3, 2, '[원신] 원소 슬라임 말랑 모찌 봉제 지퍼 파우치 3종 세트',
'<원신>의 물·바람·번개 원소 슬라임을 말랑말랑한 모찌 스판 원단으로 재현한 동글동글 지퍼 파우치 3종 구성입니다.
무선 이어폰, 립밤, 보조배터리, 인형 소품 등을 넉넉하게 수납할 수 있으며 쿠션감 있는 충전재가 내용물을 안전하게 보호합니다.', 24000, 15, '/upload/goods_05.jpg', 'genshin_slime_pouch.jpg', 'ON_SALE', 73);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (5, 6);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (5, 8);

-- [6] 게임 | 산나비 도트 아크릴 키링 & 홀로그램 스티커팩
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 4, 2, '[산나비] 금마리 사이버펑크 도트 아크릴 키링 & 홀로그램 스티커팩',
'국산 명작 인디게임 <산나비(SANABI)> 특유의 네온 조선 사이버펑크 도트 아트를 살린 사슬팔 액션 아크릴 키링과 방수 홀로그램 다이컷 스티커 팩입니다.
노트북, 태블릿, 스팀덱 케이스에 자국 없이 깔끔하게 붙였다 뗄 수 있는 고급 리무버블 원지를 사용했습니다.', 11500, 50, '/upload/goods_06.jpg', 'sanabi_pixel_keyring.jpg', 'ON_SALE', 58);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (6, 2);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (6, 5);

-- [7] 아이돌 | 뉴진스 버니즈 플러피 토끼 포카홀더 & 포토카드
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 3, 3, '[NewJeans] 버니즈 플러피 토끼 포토카드 홀더 & 홀로그램 포카 세트',
'보들보들한 화이트 플러피 페이크 퍼 소재의 토끼 귀 포토카드 홀더 키링과 파스텔 홀로그램 컨셉 포토카드 4종, 별 데코 스티커 구성입니다.
일반 규격(55x85mm) 포카를 슬리브에 끼운 채로 안전하게 수납 가능하며 진주 비즈 스트랩이 기본 포함됩니다.', 15500, 35, '/upload/goods_07.jpg', 'bunnies_poca_holder.jpg', 'ON_SALE', 129);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (7, 2);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (7, 4);

-- [8] 아이돌 | 세븐틴 캐럿봉 미니 쉐이커 키링 & 데코 스티커
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 4, 3, '[SEVENTEEN] 캐럿봉 미니 아크릴 쉐이커 키링 & 콘서트 데코 스티커',
'로즈쿼츠 & 세레니티 투톤 다이아몬드 돔 안에 반짝이는 글리터 파츠가 흔들리는 미니 응원봉 아크릴 쉐이커 키링과 응원봉 커스텀 데코 스티커 시트입니다.
콘서트 현장 가방이나 실제 응원봉 스트랩에 함께 매치하기 좋은 가벼운 무게로 제작되었습니다.', 13500, 25, '/upload/goods_08.jpg', 'carat_lightstick_keyring.jpg', 'ON_SALE', 88);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (8, 2);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (8, 5);

-- [9] 웹툰 | 전지적 독자 시점 성좌 아크릴스탠드 + 엽서북
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 2, 4, '[전지적 독자 시점] 김독자 & 유중혁 밤하늘 성좌 아크릴스탠드 + 엽서북',
'인기 웹툰 <전지적 독자 시점>의 화이트 코트 & 블랙 코트 투샷을 은박 별자리 아크릴 배경판과 함께 구성한 프리미엄 디오라마 스탠드 및 하드커버 일러스트 엽서북(12매입)입니다.
배경 아크릴에 금박·은박 포일 스탬핑 공법을 적용해 조명을 비추면 밤하늘 성좌가 은은하게 빛납니다.', 23000, 22, '/upload/goods_09.jpg', 'orv_constellation_standee.jpg', 'ON_SALE', 143);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (9, 1);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (9, 7);

-- [10] 웹툰 | 가비지타임 농구부 유니폼 10cm 솜인형 (SOLD OUT 시연용 재고 0)
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 3, 4, '[가비지타임] 지상고 농구부 유니폼 10cm 솜인형 키링 (팝업 한정판)',
'웹툰 <가비지타임> 팝업스토어 완판 화제작을 모티프로 한 10cm 농구부 유니폼 솜인형 키링입니다.
탈착 가능한 레드&블랙 메쉬 농구 저지 유니폼과 자석으로 손에 붙는 미니 봉제 농구공 파츠가 포함된 한정 수량 상품입니다. (현재 1차 수량 품절)', 19500, 0, '/upload/goods_10.jpg', 'garbagetime_basketball_plush.jpg', 'ON_SALE', 215);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (10, 2);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (10, 6);

-- [11] 버튜버 | 스텔라이브 유니버스 홀로그램 아크릴스탠드 & 포토카드
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 2, 5, '[스텔라이브] 유니버스 라이브 오로라 홀로그램 아크릴스탠드 & 포토카드',
'버튜버 그룹 <스텔라이브(StelLive)> 콘서트 스테이지 의상 컨셉의 오로라 프리즘 아크릴스탠드와 사인 인쇄 스페셜 컬렉터 포토카드 세트입니다.
초승달 글리터 아크릴 베이스와 오로라 필름 합지 가공으로 어느 각도에서나 화사한 무대 연출이 가능합니다.', 19000, 28, '/upload/goods_11.jpg', 'stellive_aurora_standee.jpg', 'ON_SALE', 91);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (11, 1);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (11, 4);

-- [12] 오리지널창작 | 말랑 복숭아 피치베어 퀼팅 파우치 & 다꾸 스티커
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status, view_cnt)
VALUES (seq_goods_id.NEXTVAL, 3, 6, '[피치베어 스튜디오] 말랑 복숭아 곰돌이 퀼팅 파우치 & 다꾸 스티커 세트',
'인기 이모티콘·소품샵 캐릭터 감성의 복숭아 볼터치 곰돌이 자수 누빔(퀼팅) 파우치와 다이어리 꾸미기용 도무송·리무버블 스티커 8종 세트입니다.
도톰한 순면 퀼팅 안감으로 아이패드 미니·보조배터리·화장품 파우치로 활용하기 좋습니다.', 17500, 40, '/upload/goods_12.jpg', 'peachbear_quilted_pouch.jpg', 'ON_SALE', 79);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (12, 5);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (12, 8);

-- ================================================================================
-- 5. 초기 샘플 주문·배송완료 및 구매확정 리뷰·찜 데이터 (평점 및 통계 시연용)
-- ================================================================================

-- 주문 #1 (구매자: user02 덕질러버 -> 프리렌 아크릴스탠드 & 전독시 성좌 스탠드 배송완료)
INSERT INTO ORDERS (order_id, buyer_id, receiver_name, receiver_phone, delivery_address, delivery_memo, total_amount, order_status, order_date)
VALUES (seq_orders_id.NEXTVAL, 3, '덕질러버', '010-3333-4444', '경기도 성남시 분당구 판교역로 235', '아크릴 파손 주의 부탁드려요!', 41500, 'ACTIVE', SYSDATE - 3);

INSERT INTO ORDER_ITEMS (order_item_id, order_id, goods_id, seller_id, quantity, unit_price, item_status, reg_date)
VALUES (seq_order_items_id.NEXTVAL, 1, 1, 2, 1, 18500, 'DELIVERED', SYSDATE - 3);

INSERT INTO ORDER_ITEMS (order_item_id, order_id, goods_id, seller_id, quantity, unit_price, item_status, reg_date)
VALUES (seq_order_items_id.NEXTVAL, 1, 9, 2, 1, 23000, 'DELIVERED', SYSDATE - 3);

-- 주문 #2 (구매자: user01 별빛공방 -> 버니즈 포카홀더 & 피치베어 파우치 배송완료)
INSERT INTO ORDERS (order_id, buyer_id, receiver_name, receiver_phone, delivery_address, delivery_memo, total_amount, order_status, order_date)
VALUES (seq_orders_id.NEXTVAL, 2, '별빛공방', '010-1111-2222', '서울특별시 마포구 양화로 160 홍대크리에이터타운 3층', '문 앞에 놓아주세요', 33000, 'ACTIVE', SYSDATE - 1);

INSERT INTO ORDER_ITEMS (order_item_id, order_id, goods_id, seller_id, quantity, unit_price, item_status, reg_date)
VALUES (seq_order_items_id.NEXTVAL, 2, 7, 3, 1, 15500, 'DELIVERED', SYSDATE - 1);

INSERT INTO ORDER_ITEMS (order_item_id, order_id, goods_id, seller_id, quantity, unit_price, item_status, reg_date)
VALUES (seq_order_items_id.NEXTVAL, 2, 12, 3, 1, 17500, 'DELIVERED', SYSDATE - 1);

-- 주문 #3 (구매자: user03 팝업콜렉터 -> 블루아카 아로나 디오라마 & 스텔라이브 스탠드 결제완료/배송준비)
INSERT INTO ORDERS (order_id, buyer_id, receiver_name, receiver_phone, delivery_address, delivery_memo, total_amount, order_status, order_date)
VALUES (seq_orders_id.NEXTVAL, 4, '팝업콜렉터', '010-5555-7777', '서울특별시 성동구 연무장길 45 성수스튜디오', '경비실에 맡겨주세요', 41000, 'ACTIVE', SYSDATE);

INSERT INTO ORDER_ITEMS (order_item_id, order_id, goods_id, seller_id, quantity, unit_price, item_status, reg_date)
VALUES (seq_order_items_id.NEXTVAL, 3, 4, 2, 1, 22000, 'DELIVERED', SYSDATE);

INSERT INTO ORDER_ITEMS (order_item_id, order_id, goods_id, seller_id, quantity, unit_price, item_status, reg_date)
VALUES (seq_order_items_id.NEXTVAL, 3, 11, 2, 1, 19000, 'PREPARING', SYSDATE);

-- 구매 확정 리뷰 5건
INSERT INTO REVIEWS (review_id, order_item_id, goods_id, writer_id, rating, content, reg_date)
VALUES (seq_reviews_id.NEXTVAL, 1, 1, 3, 5, '마법진 베이스 투명도가 진짜 미쳤어요!! 프리렌이랑 페른 같이 꽂아두니까 책상 분위기가 확 살아납니다.', SYSDATE - 2);

INSERT INTO REVIEWS (review_id, order_item_id, goods_id, writer_id, rating, content, reg_date)
VALUES (seq_reviews_id.NEXTVAL, 2, 9, 3, 5, '별자리 박 인쇄 퀄리티가 공식 팝업 굿즈 이상이에요. 엽서북 종이도 두꺼워서 소장 가치 최고입니다!', SYSDATE - 2);

INSERT INTO REVIEWS (review_id, order_item_id, goods_id, writer_id, rating, content, reg_date)
VALUES (seq_reviews_id.NEXTVAL, 3, 7, 2, 5, '토끼 털이 엄청 보들보들하고 포카 슬리브 낀 채로도 넉넉하게 잘 들어가요! 콘서트 가방에 달고 갈 예정입니다.', SYSDATE - 1);

INSERT INTO REVIEWS (review_id, order_item_id, goods_id, writer_id, rating, content, reg_date)
VALUES (seq_reviews_id.NEXTVAL, 4, 12, 2, 4, '퀼팅이 도톰해서 보조배터리 넣고 다니기 딱 좋아요. 같이 온 도무송 스티커도 너무 귀엽습니다.', SYSDATE - 1);

INSERT INTO REVIEWS (review_id, order_item_id, goods_id, writer_id, rating, content, reg_date)
VALUES (seq_reviews_id.NEXTVAL, 5, 4, 4, 5, '3단 아크릴이라 입체감이 대박이고 고래 키링까지 세트로 들어있어서 가성비 최고예요!', SYSDATE);

-- 샘플 찜하기 데이터
INSERT INTO WISHLIST (user_id, goods_id) VALUES (3, 1);
INSERT INTO WISHLIST (user_id, goods_id) VALUES (3, 4);
INSERT INTO WISHLIST (user_id, goods_id) VALUES (2, 7);
INSERT INTO WISHLIST (user_id, goods_id) VALUES (2, 10);
INSERT INTO WISHLIST (user_id, goods_id) VALUES (4, 9);
INSERT INTO WISHLIST (user_id, goods_id) VALUES (4, 10);

-- ================================================================================
-- 6. 초기 사이트 이벤트·기획전 시드 데이터 (메인 슬라이드 배너 및 이벤트 탭 연동)
-- ================================================================================
INSERT INTO EVENTS (event_id, title, subtitle, badge_text, content, banner_image, main_tag_id, period_text, status, view_cnt)
VALUES (seq_events_id.NEXTVAL,
'GoodGoods 첫 만남 웰컴 위크 · 전 상품 무료배송',
'가입 즉시 좋아하는 작가님의 굿즈 구매부터 내 창작 굿즈 판매까지! 웰컴 위크 기간 동안 수량 제한 없이 전 상품 무료배송 혜택을 드립니다.',
'웰컴 무료배송',
'안녕하세요, 취향 맞춤 크리에이터 굿즈 마켓 GoodGoods입니다!

오픈 기념 웰컴 위크 기간 동안 GoodGoods의 모든 굿즈를 배송비 부담 없이 만나보실 수 있습니다.

[혜택 안내]
1. 전 회원·전 상품 주문 금액에 관계없이 무료배송 자동 적용
2. 회원가입 즉시 별도 입점 심사 없이 나만의 굿즈 판매 등록 가능
3. 보고 싶지 않은 장르는 [장르 탐색 > 숨길 장르 설정] 또는 [유저 설정]에서 가볍게 숨기고 내 취향 굿즈만 모아보기 가능

지금 아래 추천 인기 굿즈들을 둘러보고 설레는 첫 덕질 쇼핑을 시작해 보세요!',
'/upload/event_01.jpg', NULL, '2026.12.01 ~ 2026.12.31', 'ACTIVE', 164);

INSERT INTO EVENTS (event_id, title, subtitle, badge_text, content, banner_image, main_tag_id, period_text, status, view_cnt)
VALUES (seq_events_id.NEXTVAL,
'2026 겨울 데스크테리어 페어 · 인기 아크릴 & 키링 컬렉션',
'책상과 가방을 최애로 가득 채울 영롱한 아크릴 디오라마, 10cm 솜인형 키링, 홀로그램 포카홀더 인기작을 한자리에서 만나보세요.',
'시즌 기획전',
'평범한 책상과 백팩을 나만의 최애 공간으로 바꿔줄 2026 겨울 데스크테리어 & 백꾸(가방 꾸미기) 특별 기획전입니다.

[큐레이션 포인트]
- 조명 아래 더욱 선명하게 빛나는 양면 UV 인쇄 & 포일 스탬핑 아크릴스탠드
- 가방 어디에나 포인트를 더해줄 10cm 마스코트 키링과 아크릴 쉐이커 키링
- 소중한 포토카드를 안전하고 귀엽게 보관하는 플러피 포카홀더

크리에이터들이 정성껏 준비한 소량 제작 한정 굿즈를 품절 전에 확인해 보세요!',
'/upload/event_02.jpg', NULL, '2026.12.05 ~ 2027.01.15', 'ACTIVE', 128);

INSERT INTO EVENTS (event_id, title, subtitle, badge_text, content, banner_image, main_tag_id, period_text, status, view_cnt)
VALUES (seq_events_id.NEXTVAL,
'내 책상 위 최애 자랑! 정성 가득 구매 후기 이벤트',
'배송 완료 후 마이페이지에서 생생한 구매 후기와 별점을 남겨주시면 매주 베스트 후기를 선정해 감사의 선물을 전해드립니다.',
'후기 이벤트',
'기다리던 굿즈를 무사히 받아보셨나요? 작가님들에게 큰 힘이 되는 따뜻한 구매 후기를 남겨주세요!

[참여 방법]
1. 마음에 드는 굿즈를 주문하고 배송 완료 상태가 될 때까지 설레는 마음으로 기다리기
2. 상단 [마이페이지 > 구매 내역]에서 [후기 작성] 버튼을 눌러 별점과 솔직한 감상 남기기
3. 정성스러운 후기를 남겨주신 분들 중 매주 금요일 베스트 리뷰어를 선정해 스페셜 굿즈 기프트 박스를 보내드립니다.

실제 구매자만 작성할 수 있는 믿을 수 있는 후기로 더 즐거운 굿즈 문화를 함께 만들어가요!',
'/upload/event_03.jpg', NULL, '2026.12.10 ~ 2026.12.31', 'ACTIVE', 93);

COMMIT;
