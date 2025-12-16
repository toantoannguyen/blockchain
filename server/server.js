// (1) Tải các thư viện
require("dotenv").config(); // Tải file .env đầu tiên
const express = require("express");
const cors = require("cors");
const multer = require("multer"); // Để xử lý file upload
const { Readable } = require("stream");
const pinataSDK = require("@pinata/sdk");

// (2) Cấu hình các biến
const app = express();
const port = 3001; // Backend sẽ chạy trên cổng 3001 (React thường chạy trên 3000)

// Lấy key từ file .env
const PINATA_API_KEY = process.env.PINATA_API_KEY;
const PINATA_SECRET_KEY = process.env.PINATA_SECRET_KEY;

// (3) Kết nối Pinata
const pinata = new pinataSDK(PINATA_API_KEY, PINATA_SECRET_KEY);

// (4) Cấu hình Middleware
app.use(cors()); // Cho phép React gọi API
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Cấu hình Multer để nhận file trong bộ nhớ (memory)
const upload = multer({ storage: multer.memoryStorage() });

// (5) Định nghĩa API Endpoint chính
console.log("Khởi tạo API...");

//
app.post("/api/upload", upload.single("file"), async (req, res) => {
  console.log("Đã nhận được file upload...");

  try {
    // 1. Lấy dữ liệu file từ 'multer'
    const file = req.file;
    if (!file) {
      return res
        .status(400)
        .json({ success: false, message: "Không có file nào được tải lên." });
    }

    // 2. Lấy tên bài hát từ body (React sẽ gửi kèm)
    const songTitle = req.body.title || "Untitled";
    console.log(`Đang xử lý file: ${songTitle}`);

    // 3. Biến file buffer (từ multer) thành stream
    const stream = Readable.from(file.buffer);

    // Đặt tên cho file trên IPFS (Pinata cần)
    const options = {
      pinataMetadata: {
        name: songTitle,
      },
    };

    // 4. Gọi Pinata SDK để ghim file lên IPFS
    const result = await pinata.pinFileToIPFS(stream, options);

    // 5. Lấy mã Hash từ kết quả
    const ipfsHash = result.IpfsHash;
    console.log(`Tải file lên IPFS thành công. Hash: ${ipfsHash}`);

    // 6. Trả mã Hash về cho React
    res.status(200).json({
      success: true,
      message: "Tải file lên IPFS thành công!",
      ipfsHash: ipfsHash,
    });
  } catch (error) {
    console.error("Lỗi khi tải file lên Pinata:", error.message);
    res.status(500).json({
      success: false,
      message: "Lỗi server khi tải file.",
    });
  }
});

// (6) Khởi động máy chủ
app.listen(port, () => {
  console.log(`Máy chủ Backend đang chạy tại http://localhost:${port}`);
});
