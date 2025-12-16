require("@nomicfoundation/hardhat-toolbox");

// Thêm dòng này ở trên cùng:
require("dotenv").config();

/** @type import('hardhat/config').HardhatUserConfig */

// Lấy các biến bí mật từ file .env
const SEPOLIA_RPC_URL = process.env.SEPOLIA_RPC_URL || "https";
const PRIVATE_KEY = process.env.PRIVATE_KEY || "0xkey";

module.exports = {
  solidity: "0.8.9", // Đảm bảo phiên bản này khớp với hợp đồng của bạn
  networks: {
    // Cấu hình cho mạng localhost (mạng ảo lúc nãy)
    localhost: {
      url: "http://127.0.0.1:8545",
      chainId: 31337,
    },
    // Cấu hình cho mạng SEPOLIA thật
    sepolia: {
      url: SEPOLIA_RPC_URL, // Lấy từ file .env
      accounts: [PRIVATE_KEY], // Lấy từ file .env
      chainId: 11155111, // Đây là ID của mạng Sepolia
    },
  },
};
