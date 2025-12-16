// SPDX-License-Identifier: MIT
// Sử dụng phiên bản Solidity tương thích với Hardhat 2
pragma solidity ^0.8.9;

import "hardhat/console.sol"; // Để gỡ lỗi

/**
 * @title Copyright
 * @dev Hợp đồng quản lý chứng nhận bản quyền âm nhạc.
 */
contract Copyright {

    // (1) Cấu trúc dữ liệu cho một bài hát
    struct Song {
        uint256 id;                 // ID duy nhất
        string title;               // Tiêu đề bài hát
        string ipfsHash;            // Mã hash của file âm thanh trên IPFS
        address artist;             // Địa chỉ ví của nghệ sĩ
        uint256 registrationDate;   // Dấu thời gian đăng ký (giây)
    }

    // (2) Bộ đếm để tạo ID bài hát duy nhất
    uint256 private _songIdCounter;

    // (3Module) Ánh xạ (Mapping)
    // Dùng để tra cứu thông tin bài hát từ mã hash IPFS
    mapping(string => Song) private _songByIpfsHash;
    
    // Dùng để tra cứu thông tin bài hát từ ID
    mapping(uint256 => Song) private _songById;

    // (4) Sự kiện (Event)
    // Thông báo khi có bài hát mới được đăng ký
    event SongRegistered(
        uint256 indexed id,
        string title,
        string indexed ipfsHash,
        address indexed artist
    );

    /**
     * @dev Đăng ký một bài hát mới.
     * _title: Tiêu đề của bài hát
     * _ipfsHash: Mã hash của file âm thanh trên IPFS
     */
    function registerSong(string memory _title, string memory _ipfsHash) public {
        
        // (5) Kiểm tra điều kiện:
        // Đảm bảo mã hash IPFS này chưa từng được đăng ký
        require(
            _songByIpfsHash[_ipfsHash].artist == address(0), 
            "Error: This IPFS hash has already been registered."
        );
        
        // Đảm bảo có nhập mã hash
        require(bytes(_ipfsHash).length > 0, "Error: IPFS hash is required.");
        
        // (6) Xử lý logic
        _songIdCounter++; // Tăng bộ đếm
        uint256 newSongId = _songIdCounter; // ĐÃ SỬA
        
        // Lấy địa chỉ của người gọi hàm (nghệ sĩ)
        address artistAddress = msg.sender;
        
        // Lấy dấu thời gian hiện tại
        uint256 timestamp = block.timestamp;

        // (7) Tạo bản ghi bài hát mới
        Song memory newSong = Song({
            id: newSongId,
            title: _title,
            ipfsHash: _ipfsHash,
            artist: artistAddress,
            registrationDate: timestamp
        });

        // (8) Lưu trữ bản ghi
        _songById[newSongId] = newSong;
        _songByIpfsHash[_ipfsHash] = newSong;

        // (9) Phát sự kiện
        emit SongRegistered(newSongId, _title, _ipfsHash, artistAddress);
        
        // (Gỡ lỗi) In ra console của Hardhat
        console.log("New song registered by", artistAddress, "with ID", newSongId);
    }

    /**
     * @dev Lấy thông tin bài hát bằng mã hash IPFS.
     * Đây là hàm "chỉ đọc" (view), không tốn gas khi gọi.
     */
    function getSongByIpfsHash(string memory _ipfsHash) public view returns (Song memory) {
        return _songByIpfsHash[_ipfsHash];
    }

    /**
     * @dev Lấy thông tin bài hát bằng ID.
     */
    function getSongById(uint256 _id) public view returns (Song memory) {
        return _songById[_id];
    }
}