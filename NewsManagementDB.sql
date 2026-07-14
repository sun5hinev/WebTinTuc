USE master;
GO
-- XÓA DB CŨ NẾU CÓ
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'NewsManagementDB')
BEGIN
    ALTER DATABASE NewsManagementDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NewsManagementDB;
END
GO

-- TẠO DB MỚI
CREATE DATABASE NewsManagementDB;
GO
USE NewsManagementDB;
GO

-- =============================================
-- 1. TẠO CÁC BẢNG
-- =============================================

CREATE TABLE Categories (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL,
    Slug NVARCHAR(100) UNIQUE,
    ParentId INT NULL,
    SortOrder INT DEFAULT 0,
    IsActive BIT DEFAULT 1,
    CONSTRAINT FK_Categories_Parent FOREIGN KEY (ParentId) REFERENCES Categories(Id)
);

CREATE TABLE Tags (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) UNIQUE NOT NULL,
    Slug NVARCHAR(100) UNIQUE
);

CREATE TABLE Users (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Username NVARCHAR(100) UNIQUE NOT NULL,
    Email NVARCHAR(200) UNIQUE,
    PasswordHash NVARCHAR(500) NOT NULL,
    FullName NVARCHAR(200),
    Phone NVARCHAR(15),
    Address NVARCHAR(500),
    Role NVARCHAR(20) DEFAULT 'Reader',
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME DEFAULT GETDATE()
);

CREATE TABLE Articles (
    Id BIGINT PRIMARY KEY IDENTITY(1,1),
    Title NVARCHAR(300) NOT NULL,
    Slug NVARCHAR(350) UNIQUE NOT NULL,
    Sapo NVARCHAR(500),
    Content NVARCHAR(MAX) NOT NULL,
    Thumbnail NVARCHAR(500),
    PublishDate DATETIME DEFAULT GETDATE(),
    ViewCount BIGINT DEFAULT 0,
    CategoryId INT NULL,
    AuthorId INT NULL,
    IsPremium BIT DEFAULT 0,
    IsPublished BIT DEFAULT 0,
    CreatedDate DATETIME DEFAULT GETDATE(),
    UpdatedDate DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Articles_Category FOREIGN KEY (CategoryId) REFERENCES Categories(Id) ON DELETE SET NULL,
    CONSTRAINT FK_Articles_Author FOREIGN KEY (AuthorId) REFERENCES Users(Id) ON DELETE SET NULL
);

CREATE TABLE ArticleTags (
    ArticleId BIGINT NOT NULL,
    TagId INT NOT NULL,
    PRIMARY KEY (ArticleId, TagId),
    FOREIGN KEY (ArticleId) REFERENCES Articles(Id) ON DELETE CASCADE,
    FOREIGN KEY (TagId) REFERENCES Tags(Id) ON DELETE CASCADE
);

CREATE TABLE Comments (
    Id BIGINT PRIMARY KEY IDENTITY(1,1),
    ArticleId BIGINT NOT NULL,
    UserId INT NULL,
    Content NVARCHAR(1000) NOT NULL,
    ParentId BIGINT NULL,
    CreatedDate DATETIME DEFAULT GETDATE(),
    IsApproved BIT DEFAULT 1,
    FOREIGN KEY (ArticleId) REFERENCES Articles(Id) ON DELETE CASCADE,
    FOREIGN KEY (UserId) REFERENCES Users(Id) ON DELETE SET NULL
);

CREATE TABLE SubscriptionPlans (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(200) NOT NULL,
    Slug NVARCHAR(200) UNIQUE,
    PlanType NVARCHAR(20) NOT NULL,
    Price DECIMAL(18,0) NOT NULL,
    DurationMonths INT NOT NULL,
    Description NVARCHAR(1000),
    SortOrder INT DEFAULT 0,
    IsActive BIT DEFAULT 1
);

CREATE TABLE Orders (
    Id BIGINT PRIMARY KEY IDENTITY(1,1),
    OrderCode AS 'DH' + RIGHT('00000000' + CAST(Id AS VARCHAR(10)), 8) PERSISTED UNIQUE,
    UserId INT,
    PlanId INT,
    OrderDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(18,0) NOT NULL,
    PaymentMethod NVARCHAR(50),
    PaymentStatus NVARCHAR(20) DEFAULT 'Pending',
    OrderStatus NVARCHAR(30) DEFAULT 'New',
    ShippingAddress NVARCHAR(500),
    ReceiverName NVARCHAR(200),
    ReceiverPhone NVARCHAR(15),
    TransactionId NVARCHAR(200),
    FOREIGN KEY (UserId) REFERENCES Users(Id) ON DELETE SET NULL,
    FOREIGN KEY (PlanId) REFERENCES SubscriptionPlans(Id) ON DELETE SET NULL
);

CREATE TABLE UserSubscriptions (
    Id BIGINT PRIMARY KEY IDENTITY(1,1),
    UserId INT NOT NULL,
    PlanId INT NOT NULL,
    OrderId BIGINT NULL,
    StartDate DATETIME NOT NULL,
    EndDate DATETIME NOT NULL,
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (UserId) REFERENCES Users(Id) ON DELETE CASCADE,
    FOREIGN KEY (PlanId) REFERENCES SubscriptionPlans(Id) ON DELETE CASCADE,
    FOREIGN KEY (OrderId) REFERENCES Orders(Id) ON DELETE SET NULL
);

CREATE TABLE Ads (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Title NVARCHAR(200),
    ImageUrl NVARCHAR(500),
    Link NVARCHAR(500),
    Position NVARCHAR(50),
    StartDate DATETIME,
    EndDate DATETIME,
    IsActive BIT DEFAULT 1
);

CREATE INDEX IX_Articles_Slug ON Articles(Slug);
CREATE INDEX IX_Articles_PublishDate ON Articles(PublishDate DESC);
CREATE INDEX IX_Articles_Category ON Articles(CategoryId);
CREATE INDEX IX_UserSubscriptions_Active ON UserSubscriptions(UserId, IsActive) WHERE IsActive = 1;

-- =============================================
-- 2. DỮ LIỆU MẪU (Categories, Tags, Users, Articles, Comments, Orders, Ads)
-- =============================================

-- Categories
SET IDENTITY_INSERT Categories ON;
INSERT INTO Categories (Id, Name, Slug, ParentId, SortOrder, IsActive) VALUES
(1,  N'Thời sự',         N'thoi-su',       NULL, 1, 1),
(2,  N'Chính trị',       N'chinh-tri',     1,    1, 1),
(3,  N'Kinh doanh',      N'kinh-doanh',    NULL, 2, 1),
(4,  N'Thể thao',        N'the-thao',      NULL, 3, 1),
(5,  N'Giải trí',        N'giai-tri',      NULL, 4, 1),
(6,  N'Pháp luật',       N'phap-luat',     NULL, 5, 1),
(7,  N'Sức khỏe',        N'suc-khoe',      NULL, 6, 1),
(8,  N'Công nghệ',       N'cong-nghe',     NULL, 7, 1),
(9,  N'Giáo dục',        N'giao-duc',      NULL, 8, 1),
(10, N'Du lịch',         N'du-lich',       NULL, 9, 1),
-- child categories
(11, N'AI & Machine Learning', N'ai-ml', 8, 1,1),
(12, N'Blockchain & Crypto', N'blockchain-crypto', 8, 2,1),
(13, N'Phim Việt Nam', N'phim-viet-nam',5,1,1),
(14, N'Phim Quốc tế', N'phim-quoc-te',5,2,1),
(15, N'Du lịch trong nước', N'du-lich-trong-nuoc',10,1,1),
(16, N'Du lịch quốc tế', N'du-lich-quoc-te',10,2,1);
SET IDENTITY_INSERT Categories OFF;

-- Tags
INSERT INTO Tags (Name, Slug) VALUES
(N'Bóng đá', N'bong-da'),
(N'Chứng khoán', N'chung-khoan'),
(N'COVID-19', N'covid-19'),
(N'Phim Việt', N'phim-viet'),
(N'AI', N'ai'),
(N'Bất động sản', N'bat-dong-san'),
(N'VinFast', N'vinfast'),
(N'Xe điện', N'xe-dien'),
(N'Trí tuệ nhân tạo', N'tri-tue-nhan-tao'),
(N'Du lịch biển', N'du-lich-bien'),
(N'Du lịch núi', N'du-lich-nui'),
(N'Công nghệ 5G', N'cong-nghe-5g'),
(N'Tài chính', N'tai-chinh'),
(N'Startup', N'startup'),
(N'Fitness', N'fitness'),
(N'Giải trí trong nước', N'giai-tri-trong-nuoc'),
(N'Giải trí quốc tế', N'giai-tri-quoc-te');

-- Users
SET IDENTITY_INSERT Users ON;
INSERT INTO Users (Id, Username, Email, PasswordHash, FullName, Phone, Address, Role, IsActive) VALUES
(1, N'admin',      N'admin@news.vn',       N'Admin@123', N'Quản trị viên hệ thống',     N'0901234567', N'TP.HCM', 'Admin',1),
(2, N'editor01',   N'editor@news.vn',      N'Editor@123',N'Nguyễn Văn Biên Tập',        N'0912345678', N'TP.HCM','Editor',1),
(3, N'hoanghai',   N'hoanghai@gmail.com',  N'User@123',  N'Nguyễn Hoàng Hải',           N'0938123456', N'Q.5, TP.HCM','Reader',1),
(4, N'thuhuong',   N'thuhuong@yahoo.com',  N'User@123',  N'Trần Thu Hương',             N'0987654321', N'Q.3, TP.HCM','Reader',1),
(5, N'minhquan',   N'minhquan@gmail.com',  N'User@123',  N'Lê Minh Quân',               N'0376543210', N'Hà Nội','Reader',1),
(6, N'vanchien',   N'vanchien@gmail.com',  N'User@123',  N'Nguyễn Văn Chiến',           N'0901122334', N'Đà Nẵng','Reader',1),
(7, N'linhnga',    N'linhnga@gmail.com',   N'User@123',  N'Lê Linh Nga',                N'0912233445', N'Hà Nội','Reader',1),
(8, N'tuananh',    N'tuananh@gmail.com',   N'User@123',  N'Nguyễn Tuấn Anh',            N'0933344556', N'TP.HCM','Reader',1),
(9, N'quynhhoa',   N'quynhhoa@gmail.com',  N'User@123',  N'Nguyễn Quỳnh Hoa',           N'0977766554', N'Hải Phòng','Reader',1),
(10,N'danghieu',   N'danghieu@gmail.com',  N'User@123',  N'Đặng Hiếu',                  N'0965544332', N'Cần Thơ','Editor',1);
SET IDENTITY_INSERT Users OFF;

-- SubscriptionPlans
SET IDENTITY_INSERT SubscriptionPlans ON;
INSERT INTO SubscriptionPlans (Id, Name, Slug, PlanType, Price, DurationMonths, Description, IsActive) VALUES
(1, N'Hội viên Plus - 1 tháng',   N'plus-1-thang',   'Digital', 49000,  1, N'Đọc không giới hạn bài Premium', 1),
(2, N'Hội viên Plus - 6 tháng',   N'plus-6-thang',   'Digital', 249000, 6, N'Tiết kiệm 15%', 1),
(3, N'Hội viên Plus - 12 tháng',  N'plus-12-thang',  'Digital', 449000,12, N'Tiết kiệm 23%', 1),
(4, N'Báo giấy 3 tháng (TP.HCM)', N'bao-giay-3',     'Paper',   390000, 3, N'Giao tận nơi mỗi ngày', 1),
(5, N'Báo giấy 12 tháng (toàn quốc)', N'bao-giay-12', 'Paper', 1290000,12, N'Giao 63 tỉnh thành', 1);
SET IDENTITY_INSERT SubscriptionPlans OFF;

--ARTICLES 
SET IDENTITY_INSERT Articles ON;
INSERT INTO Articles (Id, Title, Slug, Sapo, Content, Thumbnail, PublishDate, ViewCount, CategoryId, AuthorId, IsPremium, IsPublished)
VALUES
(1, N'TP.HCM thí điểm 5 tuyến xe buýt điện VinFast từ 15/12/2025', N'tphcm-xe-buyt-dien-2025', N'Từ 15/12, người dân Sài Gòn sẽ được đi xe buýt điện hiện đại không khói bụi.',
N'<p>Sở GTVT TP.HCM chính thức công bố thông tin về việc thí điểm 5 tuyến xe buýt điện VinFast mới, nhằm giảm thiểu ô nhiễm và nâng cao trải nghiệm đi lại cho người dân. Các tuyến xe mới được trang bị hệ thống định vị GPS, điều hòa, và ghế ngồi hiện đại. Đây là một bước tiến quan trọng trong việc thúc đẩy giao thông xanh, đồng thời giảm thiểu tiếng ồn và khí thải tại các tuyến đường trung tâm.</p>
<p>Người dân có thể theo dõi thời gian xe chạy thông qua ứng dụng di động, và việc mua vé cũng sẽ được thực hiện qua QR code để thuận tiện và nhanh chóng. Dự kiến, việc thí điểm sẽ kéo dài 6 tháng và được đánh giá về tính tiện lợi, độ an toàn cũng như khả năng giảm ùn tắc tại các tuyến đường chính.</p>',
N'https://picsum.photos/id/1011/800/600', '2025-12-07 07:00:00', 89200, 2, 2, 0, 1),

(2, N'Việt Nam vô địch AFF Cup 2025 sau trận chung kết nghẹt thở', N'viet-nam-vo-dich-aff-2025', N'Quang Hải ghi bàn phút 90+5, Việt Nam đánh bại Thái Lan 3-2 tại Mỹ Đình.',
N'<p>Trong trận chung kết AFF Cup 2025, đội tuyển Việt Nam đã thể hiện bản lĩnh xuất sắc khi giành chiến thắng 3-2 trước Thái Lan. Quang Hải là người ghi bàn quyết định ở phút bù giờ, mang về niềm vui vô bờ cho hàng triệu cổ động viên trên khắp cả nước.</p>
<p>Toàn bộ trận đấu diễn ra trong không khí nghẹt thở, với nhiều cơ hội bị bỏ lỡ và những pha cứu thua xuất sắc từ thủ môn. Chiến thắng này không chỉ nâng cao vị thế bóng đá Việt Nam ở khu vực Đông Nam Á mà còn khẳng định tinh thần thi đấu đầy quyết tâm của các cầu thủ.</p>',
N'https://picsum.photos/id/1021/800/600', '2025-12-06 23:30:00', 1823400, 4, 2, 0, 1),

(3, N'Vingroup tăng trần 12 phiên liên tiếp, vốn hóa vượt 600.000 tỉ', N'vingroup-tang-tran-2025', N'VinFast chuẩn bị niêm yết Nasdaq quý 1/2026 (bài Premium)',
N'<p>Cổ phiếu Vingroup đã có 12 phiên tăng trần liên tiếp, đưa vốn hóa thị trường vượt mức 600.000 tỉ đồng. VinFast, công ty con nổi bật trong lĩnh vực ô tô điện, chuẩn bị kế hoạch niêm yết trên sàn Nasdaq vào quý 1/2026, thu hút sự quan tâm lớn từ các nhà đầu tư quốc tế.</p>
<p>Phân tích thị trường cho thấy đà tăng này được thúc đẩy bởi nhiều yếu tố, bao gồm kết quả kinh doanh khả quan, các dự án mới về bất động sản và ô tô điện, cũng như sự quan tâm của các quỹ đầu tư ngoại. Chuyên gia dự báo Vingroup có thể duy trì xu hướng tích cực trong những tháng tới nếu giữ được chiến lược phát triển bền vững và quản trị rủi ro hiệu quả.</p>',
N'https://picsum.photos/id/1031/800/600', '2025-12-07 09:15:00', 178000, 3, 2, 1, 1),

(4, N'Điện ảnh Việt đạt doanh thu kỷ lục 1.500 tỉ đồng năm 2025', N'phim-viet-1500-ty', N'Lật Mặt 9 và Mai dẫn đầu phòng vé.',
N'<p>Năm 2025 là năm bùng nổ của điện ảnh Việt khi tổng doanh thu đạt 1.500 tỉ đồng, trong đó Lật Mặt 9 và Mai là những bộ phim dẫn đầu phòng vé. Sự phát triển mạnh mẽ của các hệ thống rạp chiếu và công nghệ trình chiếu hiện đại đã tạo điều kiện thuận lợi cho ngành điện ảnh trong nước.</p>
<p>Đồng thời, các bộ phim Việt Nam được đánh giá cao về nội dung, hình ảnh và kỹ xảo, thu hút đông đảo khán giả cả trong nước và quốc tế. Ngành điện ảnh đang trên đà phát triển mạnh mẽ, mở ra cơ hội hợp tác với các đối tác quốc tế và thu hút nguồn đầu tư lớn hơn trong tương lai.</p>',
N'https://picsum.photos/id/1031/800/600', '2025-12-05 14:00:00', 256000, 5, 2, 0, 1),

(5, N'Bắt đường dây ma túy 15kg từ Campuchia về TP.HCM', N'bat-ma-tuy-15kg', N'Cục C04 triệt phá chuyên án lớn nhất từ đầu năm.',
N'<p>Cục C04 phối hợp cùng các đơn vị chức năng đã triệt phá đường dây ma túy vận chuyển 15kg từ Campuchia về TP.HCM. Các đối tượng sử dụng container cải tiến để giấu ma túy, nhưng đã bị lực lượng chức năng phát hiện và bắt giữ kịp thời.</p>
<p>Hành động này góp phần ngăn chặn các hoạt động buôn bán ma túy lớn, đảm bảo an ninh trật tự và an toàn cho người dân. Các cơ quan chức năng cam kết tiếp tục triển khai các biện pháp mạnh để phòng chống tội phạm ma túy, đồng thời nâng cao ý thức cộng đồng về tác hại của ma túy.</p>',
N'https://picsum.photos/id/1051/800/600', '2025-12-06 19:20:00', 134000, 6, 2, 0, 1),

(6, N'Việt Nam sắp ban hành Luật Trí tuệ nhân tạo vào cuối 2025', N'luat-ai-vietnam-2025', N'Chiến lược quốc gia về AI được cập nhật (Premium)',
N'<p>Chính phủ Việt Nam dự kiến ban hành Luật Trí tuệ nhân tạo vào cuối năm 2025, nhằm xây dựng khung pháp lý cho phát triển AI và quản lý rủi ro công nghệ. Chiến lược quốc gia về AI đã được cập nhật để phù hợp với xu hướng công nghệ toàn cầu.</p>
<p>Luật sẽ quy định các nguyên tắc về bảo mật dữ liệu, quyền lợi người dùng, trách nhiệm của nhà phát triển và doanh nghiệp. Đây là bước quan trọng giúp Việt Nam khai thác tiềm năng AI một cách hiệu quả, đồng thời đảm bảo an toàn, minh bạch trong việc ứng dụng công nghệ.</p>',
N'https://picsum.photos/id/1069/800/600', '2025-12-04 08:00:00', 198000, 11, 2, 1, 1),

(7, N'ĐH Quốc gia TP.HCM công bố điểm chuẩn 2025: ngành AI lấy 29,8 điểm', N'diem-chuan-dhqg-2025', N'Hơn 18.000 chỉ tiêu đại học chính quy.',
N'<p>ĐH Quốc gia TP.HCM công bố điểm chuẩn 2025 cho các ngành học, trong đó ngành AI lấy 29,8 điểm – mức cao nhất năm nay. Hơn 18.000 chỉ tiêu được phân bổ cho các chương trình đại học chính quy, thu hút đông đảo thí sinh đăng ký.</p>
<p>Ngành AI được đánh giá là ngành hot với cơ hội nghề nghiệp rộng mở, thu nhập cao và khả năng phát triển trong tương lai. Nhà trường đã công bố các chính sách học bổng và hỗ trợ sinh viên, giúp các em có điều kiện học tập tốt nhất.</p>',
N'https://picsum.photos/id/1074/800/600', '2025-12-03 17:00:00', 312000, 9, 2, 0, 1),

(8, N'Lễ hội trà quốc tế World T.E.A Fest 2025 tại Đà Lạt', N'le-hoi-tra-da-lat-2025', N'Hơn 50 quốc gia tham gia từ 10-15/12/2025.',
N'<p>Lễ hội trà quốc tế World T.E.A Fest 2025 diễn ra tại Đà Lạt từ ngày 10-15/12 với sự tham gia của hơn 50 quốc gia. Sự kiện mang đến trải nghiệm độc đáo cho du khách với hơn 300 loại trà nổi tiếng thế giới.</p>
<p>Khách tham quan có thể tham gia các buổi hội thảo, workshop về trà, thưởng thức trà truyền thống, và trải nghiệm các món ăn đặc sản. Đây là cơ hội để quảng bá văn hóa trà Việt Nam ra thế giới, đồng thời thu hút khách du lịch trong nước và quốc tế, thúc đẩy kinh tế địa phương.</p>',
N'https://picsum.photos/id/1084/800/600', '2025-12-01 10:00:00', 98700, 15, 2, 0, 1);

-- 50 bài viết tự động
DECLARE @i INT = 9;
WHILE @i <= 58
BEGIN
    INSERT INTO Articles (Id, Title, Slug, Sapo, Content, Thumbnail, PublishDate, ViewCount, CategoryId, AuthorId, IsPremium, IsPublished)
    VALUES (
        @i,
        N'Tin nóng ngày ' + CAST(@i AS NVARCHAR) + N'/12/2025',
        N'tin-nong-' + CAST(@i AS NVARCHAR) + N'-2025',
        N'Cập nhật nhanh tin tức mới nhất trong ngày...',
        N'<p>Nội dung chi tiết bài viết số ' + CAST(@i AS NVARCHAR) + N' với hình ảnh minh họa đẹp mắt.</p>',
        'https://picsum.photos/800/600?random=' + CAST(@i AS VARCHAR),
        DATEADD(HOUR, -(@i*2), GETDATE()),
        ABS(CHECKSUM(NEWID())) % 250000 + 10000,
        (@i % 16) + 1,
        ((@i % 8) + 2),
        CASE WHEN @i % 7 = 0 THEN 1 ELSE 0 END,
        1
    );
    SET @i += 1;
END
SET IDENTITY_INSERT Articles OFF;

-- ARTICLE TAGS
INSERT INTO ArticleTags (ArticleId, TagId) VALUES
(1,7),(1,8),(2,1),(3,2),(3,7),(4,4),(5,3),(6,5),(6,10),(7,5),(7,11),(8,10),
(9,1),(10,2),(11,3),(12,4),(13,5),(14,6),(15,7),(16,8),(17,1),(18,2),
(19,3),(20,4),(21,5),(22,6),(23,7),(24,8),(25,9),(26,10),(27,11),(28,12),
(29,13),(30,14),(31,15),(32,16),(33,1),(34,2),(35,3),(36,4),(37,5),(38,6),
(39,7),(40,8),(41,9),(42,10),(43,11),(44,12),(45,13),(46,14),(47,15),(48,16),
(49,1),(50,2),(51,3),(52,4),(53,5),(54,6),(55,7),(56,8),(57,9),(58,10);

-- COMMENTS
INSERT INTO Comments (ArticleId, UserId, Content, CreatedDate, IsApproved) VALUES
(2,3,N'Quang Hải quá đỉnh luôn!', GETDATE(),1),
(2,4,N'Chúc mừng đội tuyển Việt Nam vô địch!!!', GETDATE(),1),
(3,5,N'VIC còn tăng nữa không anh em ơi?', GETDATE(),1),
(1,3,N'Xe buýt điện đẹp quá, mong sớm có ở Hà Nội', GETDATE(),1),
(6,6,N'Rất mong luật AI sớm được ban hành', GETDATE(),1),
(7,7,N'Tuyệt vời, ngành AI quá hot', GETDATE(),1),
(8,8,N'Mình sẽ tham gia lễ hội trà này', GETDATE(),1),
(10,9,N'Tin nóng cập nhật kịp thời!', GETDATE(),1);

-- ORDERS
SET IDENTITY_INSERT Orders ON;
INSERT INTO Orders (Id, UserId, PlanId, TotalAmount, PaymentMethod, PaymentStatus, OrderStatus, TransactionId) VALUES
(1, 3, 2, 249000, N'Momo',     N'Completed', N'Completed', N'MOMO20251208001'),
(2, 4, 3, 449000, N'ZaloPay',  N'Completed', N'Completed', N'ZLP20251208002'),
(3, 6, 1, 49000,  N'Momo',     N'Completed', N'Completed', N'MOMO20251208003'),
(4, 7, 2, 249000, N'Bank',     N'Pending',   N'New',       N'BANK20251208004');
SET IDENTITY_INSERT Orders OFF;

-- USER SUBSCRIPTIONS
SET IDENTITY_INSERT UserSubscriptions ON;
INSERT INTO UserSubscriptions (Id, UserId, PlanId, OrderId, StartDate, EndDate, IsActive) VALUES
(1, 3, 2, 1, '2025-12-08', '2026-06-08', 1),
(2, 4, 3, 2, '2025-12-08', '2026-12-08', 1),
(3, 6, 1, 3, '2025-12-09', '2026-01-09', 1),
(4, 7, 2, 4, '2025-12-10', '2026-06-10', 1);
SET IDENTITY_INSERT UserSubscriptions OFF;

-- ADS
INSERT INTO Ads (Title, ImageUrl, Link, Position, IsActive) VALUES
(
 N'Shopee 12.12 Siêu Sale',
 N'https://upload.wikimedia.org/wikipedia/commons/5/5e/Shopee_logo.svg',
 N'https://shopee.vn',
 N'Top', 1
),
(
 N'VinFast VF e34 – Xe điện Việt',
 N'https://upload.wikimedia.org/wikipedia/commons/3/3e/VinFast_logo.svg',
 N'https://vinfastauto.com',
 N'Sidebar', 1
),
(
 N'Samsung Galaxy Z Fold 6',
 N'https://upload.wikimedia.org/wikipedia/commons/2/24/Samsung_Logo.svg',
 N'https://www.samsung.com',
 N'Sidebar', 1
),
(
 N'Dell XPS 15 giảm giá 20%',
 N'https://upload.wikimedia.org/wikipedia/commons/1/18/Dell_logo_2016.svg',
 N'https://www.dell.com',
 N'Bottom', 1
),
(
 N'Lazada sale cuối năm',
 N'https://upload.wikimedia.org/wikipedia/commons/6/63/Lazada_logo.svg',
 N'https://www.lazada.vn',
 N'Top', 1
);


ALTER TABLE Orders
ADD Quantity INT DEFAULT 1;
