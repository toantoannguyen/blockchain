// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

// IMPORT CÁC TIÊU CHUẨN TỪ OPENZEPPELIN
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/utils/Counters.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";
import "hardhat/console.sol";

/**
 * @title CopyrightNFT
 * @dev Kết hợp ERC721 (NFT) và ERC2981 (Royalty) để chứng nhận bản quyền âm nhạc
 */
contract CopyrightNFT is ERC721, ERC721URIStorage, ERC2981 {
    
    // SỬ DỤNG BỘ ĐẾM CHO TOKEN ID
    using Counters for Counters.Counter;
    Counters.Counter private _tokenIdCounter;

    // CẤU TRÚC DỮ LIỆU ĐỂ LƯU THÔNG TIN BÀI HÁT
    struct Song {
        string title;               // Tiêu đề bài hát
        address artist;             // Địa chỉ ví của nghệ sĩ
        uint256 registrationDate;   // Dấu thời gian đăng ký
        string ipfsHash;            // Mã hash của file âm thanh trên IPFS
    }

    // ÁNH XẠ (MAPPING)
    mapping(uint256 => Song) public songData;           // Token ID -> Thông tin bài hát
    mapping(string => uint256) public tokenIdByIpfsHash; // IPFS Hash -> Token ID (kiểm tra trùng lặp)

    // SỰ KIỆN (EVENTS)
    event CopyrightMinted(
        uint256 indexed tokenId,
        address indexed artist,
        string title,
        string ipfsHash,
        uint256 registrationDate
    );

    // HÀM KHỞI TẠO
    constructor() ERC721("Music Copyright Token", "MCT") {
        console.log("Hop dong CopyrightNFT (ERC721 + ERC2981) da duoc trien khai.");
    }

    // HÀM ĐĂNG KÝ BẢN QUYỀN - ĐÚC NFT
    /**
     * @dev Đúc NFT bản quyền cho bài hát
     * @param _songTitle Tiêu đề bài hát
     * @param _ipfsHash Mã hash IPFS của file âm thanh
     */
    function mintCopyright(string memory _songTitle, string memory _ipfsHash) public {
        
        // Kiểm tra dữ liệu đầu vào
        require(bytes(_songTitle).length > 0, "Tieu de bai hat khong duoc de trong");
        require(bytes(_ipfsHash).length > 0, "IPFS hash khong duoc de trong");
        
        // Kiểm tra trùng lặp
        require(
            tokenIdByIpfsHash[_ipfsHash] == 0, 
            "Loi: IPFS hash nay da duoc dang ky truoc do"
        );

        // Lấy địa chỉ người đăng ký (nghệ sĩ)
        address artist = msg.sender;
        
        // Tạo Token ID mới
        _tokenIdCounter.increment();
        uint256 newTokenId = _tokenIdCounter.current();

        // ĐÚC NFT MỚI cho nghệ sĩ
        _safeMint(artist, newTokenId);
        
        // LƯU METADATA (URI trỏ đến IPFS)
        _setTokenURI(newTokenId, _ipfsHash);

        // THIẾT LẬP TIỀN BẢN QUYỀN (ROYALTY) - 10%
        // 1000 = 10.00% (theo chuẩn ERC2981: basis points, 10000 = 100%)
        uint96 royaltyFee = 1000; 
        _setTokenRoyalty(newTokenId, artist, royaltyFee);

        // LƯU THÔNG TIN BÀI HÁT
        songData[newTokenId] = Song({
            title: _songTitle,
            artist: artist,
            registrationDate: block.timestamp,
            ipfsHash: _ipfsHash
        });
        
        // Lưu mapping ngược để kiểm tra trùng lặp
        tokenIdByIpfsHash[_ipfsHash] = newTokenId;

        // Phát sự kiện
        emit CopyrightMinted(newTokenId, artist, _songTitle, _ipfsHash, block.timestamp);

        console.log("Da duc NFT ban quyen ID %s cho nghe si %s", newTokenId, artist);
    }
    
    // HÀM LẤY THÔNG TIN BÀI HÁT
    /**
     * @dev Trả về thông tin chi tiết của bài hát
     * @param tokenId ID của NFT
     */
    function getSongInfo(uint256 tokenId) public view returns (
        string memory title,
        address artist,
        uint256 registrationDate,
        string memory ipfsHash
    ) {
        require(_exists(tokenId), "Token ID khong ton tai");
        
        Song memory song = songData[tokenId];
        return (
            song.title,
            song.artist,
            song.registrationDate,
            song.ipfsHash
        );
    }

    // HÀM KIỂM TRA IPFS HASH ĐÃ ĐƯỢC ĐĂNG KÝ CHƯA
    /**
     * @dev Kiểm tra xem một IPFS hash đã được đăng ký chưa
     * @param _ipfsHash Mã hash cần kiểm tra
     */
    function isHashRegistered(string memory _ipfsHash) public view returns (bool) {
        return tokenIdByIpfsHash[_ipfsHash] != 0;
    }

    // HÀM LẤY TỔNG SỐ NFT ĐÃ ĐÚC
    /**
     * @dev Trả về tổng số NFT đã được đúc
     */
    function totalSupply() public view returns (uint256) {
        return _tokenIdCounter.current();
    }

    // HÀM CẬP NHẬT ROYALTY (Chỉ chủ sở hữu NFT mới có thể thay đổi)
    /**
     * @dev Cập nhật phần trăm royalty cho NFT
     * @param tokenId ID của NFT
     * @param receiver Địa chỉ nhận royalty
     * @param feeNumerator Phần trăm royalty (basis points, 1000 = 10%)
     */
    function updateRoyalty(uint256 tokenId, address receiver, uint96 feeNumerator) public {
        require(ownerOf(tokenId) == msg.sender, "Chi chu so huu moi co the cap nhat royalty");
        require(feeNumerator <= 10000, "Royalty khong the vuot qua 100%");
        
        _setTokenRoyalty(tokenId, receiver, feeNumerator);
    }

    // CÁC HÀM BẮT BUỘC (Override functions)
    
    /**
     * @dev Trả về URI của token
     */
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    /**
     * @dev Kiểm tra interface được hỗ trợ
     */
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage, ERC2981)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }

    /**
     * @dev Hook được gọi trước khi token bị đốt (burn)
     */
    function _burn(uint256 tokenId) internal override(ERC721, ERC721URIStorage) {
        super._burn(tokenId);
        _resetTokenRoyalty(tokenId);
    }
}