// Import thư viện ethers từ Hardhat
const { ethers } = require("hardhat");

async function main() {
  // 1. Lấy "bản thiết kế" (Contract Factory) của hợp đồng MỚI
  const CopyrightNFT = await ethers.getContractFactory("CopyrightNFT"); // <-- ĐÃ THAY ĐỔI

  // 2. Ra lệnh triển khai hợp đồng
  console.log("Đang triển khai (deploying) hợp đồng CopyrightNFT (ERC721)...");
  const copyrightNFTContract = await CopyrightNFT.deploy(); // <-- ĐÃ THAY ĐỔI

  // 3. Đợi cho đến khi hợp đồng được triển khai xong
  await copyrightNFTContract.waitForDeployment();

  // 4. Lấy địa chỉ của hợp đồng vừa triển khai
  const contractAddress = await copyrightNFTContract.getAddress();

  console.log(
    `Hợp đồng CopyrightNFT đã được triển khai tại địa chỉ: ${contractAddress}`
  ); // <-- ĐÃ THAY ĐỔI
}

// Xử lý lỗi
main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
