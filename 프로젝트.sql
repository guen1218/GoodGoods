-- ================================================================================
-- GoodGoods (굿즈 판매 사이트) Oracle DB 스키마 및 초기 데이터 스크립트
-- 대상 DBMS : Oracle AI Database 26ai Free (jdbc:oracle:thin:@localhost:1521/FREE)
-- 요구사항  : DATA-001 (11개 테이블, 복합 PK, FK, CHECK 제약조건 및 시퀀스)
-- ================================================================================

/* 기존 객체 초기화가 필요한 경우 아래 주석을 해제하여 실행하세요.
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

-- ================================================================================
-- 2. 테이블 생성 (총 11개 테이블)
-- ================================================================================

-- (1) 회원 테이블 (USERS)
-- 권한(role): USER(일반 구매/판매 통합 회원), ADMIN(관리자)
-- 상태(status): ACTIVE(정상), SUSPENDED(정지), WITHDRAWN(탈퇴 논리삭제)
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
-- 대표태그(main_tag_id) NOT NULL로 대표태그 1개 필수 보장
-- 상태(status): ON_SALE(판매중), STOPPED(판매자 판매중단/논리삭제), BLIND(관리자 강제 판매중지)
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
-- 항목별 배송 상태(item_status): PAID(결제완료) -> PREPARING(배송준비) -> SHIPPING(배송중) -> DELIVERED(배송완료) / CANCELLED(취소)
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
-- order_item_id UNIQUE 제약으로 주문 항목당 1회 작성 보장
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

-- 조회 성능 향상을 위한 인덱스
CREATE INDEX idx_goods_main_status ON GOODS(main_tag_id, status);
CREATE INDEX idx_goods_seller ON GOODS(seller_id);
CREATE INDEX idx_oi_order ON ORDER_ITEMS(order_id);
CREATE INDEX idx_oi_seller ON ORDER_ITEMS(seller_id);
CREATE INDEX idx_rev_goods ON REVIEWS(goods_id);

-- ================================================================================
-- 3. 초기 마스터 데이터 등록 (테스트 계정 및 기본 태그·샘플 굿즈)
-- ================================================================================
-- 테스트 계정 비밀번호 안내 (SHA-256 + Salt 암호화 적용):
--   관리자 : admin  / admin1234
--   회원1  : user01 / user1234 (닉네임: 별빛공방)
--   회원2  : user02 / user1234 (닉네임: 덕질러버)

INSERT INTO USERS (user_id, login_id, password, salt, nickname, email, phone, address, role, status)
VALUES (seq_users_id.NEXTVAL, 'admin', '776e1a6f0818aa5c335fd30a263fe33dd786421424a36d75fdaca4347483b970', 'gg_salt_admin_2026', '시스템관리자', 'admin@goodgoods.kr', '010-0000-0000', '서울특별시 금천구 가산디지털1로 1', 'ADMIN', 'ACTIVE');

INSERT INTO USERS (user_id, login_id, password, salt, nickname, email, phone, address, role, status)
VALUES (seq_users_id.NEXTVAL, 'user01', '02298b6a49ccfc7bf8faaa3ec692fde0393dca9a7a9c587fbe5fdbe6dfe11ff0', 'gg_salt_user01_2026', '별빛공방', 'star@goodgoods.kr', '010-1111-2222', '서울특별시 마포구 양화로 120', 'USER', 'ACTIVE');

INSERT INTO USERS (user_id, login_id, password, salt, nickname, email, phone, address, role, status)
VALUES (seq_users_id.NEXTVAL, 'user02', 'd565a8fa9cc480ee628026ec75bb311cad6e1eb42661f695d58ec2f2450e534f', 'gg_salt_user02_2026', '덕질러버', 'lover@goodgoods.kr', '010-3333-4444', '경기도 성남시 분당구 판교역로 235', 'USER', 'ACTIVE');

-- 대표태그 마스터 (장르/컨셉)
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '애니메이션', 'Y');
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '게임', 'Y');
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '아이돌', 'Y');
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '웹툰', 'Y');
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '버튜버', 'Y');
INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, '오리지널창작', 'Y');

-- 서브태그 마스터 (품목/속성)
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '아크릴스탠드', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '키링', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '캔뱃지', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '포토카드', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '스티커', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '인형/봉제', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '포스터/엽서', 'Y');
INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, '파우치/패브릭', 'Y');

-- 샘플 굿즈 4종 (user01, user02 등록)
INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, status)
VALUES (seq_goods_id.NEXTVAL, 2, 1, '은하수 마법소녀 양면 아크릴스탠드', '선명한 UV 인쇄와 오로라 받침대로 제작된 한정판 양면 아크릴스탠드입니다. 높이 약 15cm.', 16500, 25, NULL, 'ON_SALE');
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (1, 1);

INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, status)
VALUES (seq_goods_id.NEXTVAL, 2, 2, '픽셀 던전 용사 도트 아크릴 키링 세트', '레트로 픽셀 감성으로 디자인한 용사 파티 아크릴 키링 + 홀로그램 스티커 특전 구성입니다.', 9500, 40, NULL, 'ON_SALE');
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (2, 2);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (2, 5);

INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, status)
VALUES (seq_goods_id.NEXTVAL, 3, 3, '콘서트 응원봉 꾸미기 포토카드 홀더 & 캔뱃지', '탑로더 수납이 가능한 플러피 포카 홀더와 글리터 캔뱃지 세트입니다.', 14000, 15, NULL, 'ON_SALE');
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (3, 3);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (3, 4);

INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, status)
VALUES (seq_goods_id.NEXTVAL, 3, 6, '구름 솜뭉치 말랑 10cm 솜인형', '창작 캐릭터 구름이를 모티브로 만든 보들보들 10cm 솜인형입니다. 군번줄 포함.', 19000, 0, NULL, 'ON_SALE');
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (4, 2);
INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (4, 6);

COMMIT;
