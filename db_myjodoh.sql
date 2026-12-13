-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 13 Des 2026 pada 11.14
-- Versi server: 10.4.32-MariaDB
-- Versi PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `db_myjodoh`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `communities`
--

CREATE TABLE `communities` (
  `id` int(11) NOT NULL,
  `creator_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` varchar(255) DEFAULT '',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `communities`
--

INSERT INTO `communities` (`id`, `creator_id`, `name`, `description`, `created_at`) VALUES
(1, 1, 'Kopi & Senja Surabaya ☕', 'Tempat ngumpul pecinta kopi & diskusi santai!', '2026-12-02 07:57:20'),
(2, 2, 'Movie & Chill Indie 🎬', 'Rekomendasi film akhir pekan dan bedah sinema bareng', '2026-12-02 07:57:21'),
(3, 3, 'Kuliner Hidden Gem 🍜', 'Berburu kuliner enak dan terjangkau di sekitar kita', '2026-12-02 07:57:21'),
(4, 4, 'Pecinta anim anim 🌸', 'Selamat datang di komunitas!', '2026-12-09 08:19:35');

-- --------------------------------------------------------

--
-- Struktur dari tabel `community_members`
--

CREATE TABLE `community_members` (
  `id` int(11) NOT NULL,
  `community_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `role` enum('admin','member') DEFAULT 'member',
  `joined_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `community_members`
--

INSERT INTO `community_members` (`id`, `community_id`, `user_id`, `role`, `joined_at`) VALUES
(1, 1, 1, 'admin', '2026-12-02 07:57:21'),
(2, 2, 2, 'admin', '2026-12-02 07:57:21'),
(3, 3, 3, 'admin', '2026-12-02 07:57:21'),
(4, 4, 4, 'admin', '2026-12-09 08:19:35'),
(5, 4, 108, 'member', '2026-12-09 08:19:45'),
(8, 3, 108, 'member', '2026-12-09 08:19:52');

-- --------------------------------------------------------

--
-- Struktur dari tabel `community_messages`
--

CREATE TABLE `community_messages` (
  `id` int(11) NOT NULL,
  `community_id` int(11) NOT NULL,
  `sender_id` int(11) NOT NULL,
  `message` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `community_messages`
--

INSERT INTO `community_messages` (`id`, `community_id`, `sender_id`, `message`, `created_at`) VALUES
(1, 1, 1, 'Halo semuanya! Aku Nadia Putri, selamat datang di Kopi & Senja Surabaya ☕ 👋', '2026-12-02 07:57:21'),
(2, 2, 2, 'Halo semuanya! Aku Alya Rahma, selamat datang di Movie & Chill Indie 🎬 👋', '2026-12-02 07:57:21'),
(3, 3, 3, 'Halo semuanya! Aku Clarissa Wijaya, selamat datang di Kuliner Hidden Gem 🍜 👋', '2026-12-02 07:57:21'),
(4, 4, 4, 'Halo semuanya! Selamat datang di komunitas baru ini 🎉', '2026-12-09 08:19:35');

-- --------------------------------------------------------

--
-- Struktur dari tabel `matches`
--

CREATE TABLE `matches` (
  `id` int(11) NOT NULL,
  `user1_id` int(11) NOT NULL,
  `user2_id` int(11) NOT NULL,
  `matched_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `matches`
--

INSERT INTO `matches` (`id`, `user1_id`, `user2_id`, `matched_at`) VALUES
(1, 4, 102, '2026-12-02 04:43:51'),
(2, 4, 1, '2026-12-03 02:01:44'),
(3, 4, 2, '2026-12-03 02:01:45'),
(4, 4, 101, '2026-12-09 05:43:51'),
(5, 108, 4, '2026-12-09 08:16:36'),
(6, 108, 102, '2026-12-13 08:55:40');

-- --------------------------------------------------------

--
-- Struktur dari tabel `messages`
--

CREATE TABLE `messages` (
  `id` int(11) NOT NULL,
  `match_id` int(11) NOT NULL,
  `sender_id` int(11) NOT NULL,
  `message` text NOT NULL,
  `sent_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `messages`
--

INSERT INTO `messages` (`id`, `match_id`, `sender_id`, `message`, `sent_at`) VALUES
(1, 1, 4, 'hi', '2026-12-02 04:47:22'),
(2, 1, 102, 'hi juga', '2026-12-02 04:51:48'),
(3, 1, 102, 'haloo, kamu siapa', '2026-12-02 05:05:11'),
(4, 1, 4, 'aku Rey', '2026-12-02 05:05:27'),
(5, 1, 102, 'oalaa', '2026-12-02 05:09:13'),
(6, 1, 4, 'ohh gitu', '2026-12-02 05:09:23'),
(7, 1, 4, 'halo kak', '2026-12-03 01:59:35'),
(8, 1, 102, 'hai juga', '2026-12-03 01:59:41'),
(9, 3, 4, 'Om', '2026-12-07 07:58:13'),
(10, 3, 4, 'hi', '2026-12-09 05:43:47'),
(11, 1, 102, 'hai hai', '2026-12-09 06:38:53'),
(12, 5, 108, 'halo bang', '2026-12-09 08:16:42'),
(13, 5, 4, 'hi juga', '2026-12-09 08:18:46'),
(15, 5, 108, 'hihi', '2026-12-13 07:43:07');

-- --------------------------------------------------------

--
-- Struktur dari tabel `swipes`
--

CREATE TABLE `swipes` (
  `id` int(11) NOT NULL,
  `swiper_id` int(11) NOT NULL,
  `target_id` int(11) NOT NULL,
  `action` enum('like','pass') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `swipes`
--

INSERT INTO `swipes` (`id`, `swiper_id`, `target_id`, `action`, `created_at`) VALUES
(13, 1, 4, 'like', '2026-12-02 04:41:41'),
(14, 2, 4, 'like', '2026-12-02 04:41:41'),
(15, 101, 4, 'like', '2026-12-02 04:41:41'),
(78, 102, 1, 'like', '2026-12-03 02:04:39'),
(79, 102, 2, 'like', '2026-12-03 02:04:40'),
(85, 108, 4, 'like', '2026-12-09 08:16:36'),
(87, 108, 102, 'pass', '2026-12-13 08:55:40'),
(88, 102, 108, 'like', '2026-12-13 08:55:40'),
(89, 108, 1, 'pass', '2026-12-13 08:55:52'),
(90, 108, 2, 'pass', '2026-12-13 08:56:04'),
(91, 108, 3, 'pass', '2026-12-13 08:56:04'),
(92, 108, 101, 'pass', '2026-12-13 08:56:05'),
(94, 108, 103, 'pass', '2026-12-13 08:56:05'),
(95, 108, 104, 'pass', '2026-12-13 08:56:06'),
(102, 4, 1, 'like', '2026-12-13 09:06:29'),
(136, 105, 1, 'like', '2026-12-13 09:41:59'),
(137, 105, 2, 'like', '2026-12-13 09:41:59'),
(138, 105, 3, 'like', '2026-12-13 09:41:59'),
(139, 105, 4, 'pass', '2026-12-13 09:42:00'),
(140, 105, 101, 'pass', '2026-12-13 09:42:00'),
(141, 105, 102, 'pass', '2026-12-13 09:42:00'),
(142, 105, 103, 'like', '2026-12-13 09:42:00'),
(143, 105, 104, 'like', '2026-12-13 09:42:00'),
(144, 105, 106, 'like', '2026-12-13 09:42:01'),
(145, 105, 107, 'like', '2026-12-13 09:42:01'),
(146, 105, 108, 'like', '2026-12-13 09:42:01'),
(147, 106, 1, 'pass', '2026-12-13 10:03:27'),
(148, 106, 2, 'pass', '2026-12-13 10:03:28'),
(149, 106, 3, 'pass', '2026-12-13 10:03:29'),
(150, 106, 4, 'pass', '2026-12-13 10:03:29'),
(151, 4, 2, 'pass', '2026-12-13 10:12:48'),
(152, 4, 3, 'pass', '2026-12-13 10:12:48'),
(153, 4, 101, 'pass', '2026-12-13 10:12:49'),
(154, 4, 102, 'pass', '2026-12-13 10:12:49'),
(155, 4, 103, 'like', '2026-12-13 10:12:50'),
(156, 4, 104, 'pass', '2026-12-13 10:12:51'),
(157, 4, 105, 'like', '2026-12-13 10:12:51'),
(158, 4, 106, 'pass', '2026-12-13 10:12:54'),
(159, 4, 107, 'like', '2026-12-13 10:12:55'),
(160, 4, 108, 'like', '2026-12-13 10:12:55');

-- --------------------------------------------------------

--
-- Struktur dari tabel `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `username` varchar(50) DEFAULT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `age` int(11) DEFAULT NULL,
  `gender` enum('Pria','Wanita') DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `bio` text DEFAULT NULL,
  `photo_url` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `users`
--

INSERT INTO `users` (`id`, `name`, `username`, `email`, `password`, `age`, `gender`, `city`, `bio`, `photo_url`, `created_at`) VALUES
(1, 'Nadia Putri', 'nadia_putri_1', 'nadia@myjodoh.com', '$2b$10$RrcdHB.Yh0WfIS0D8o1kaubNDMMXVDJedX8iKLOTPVnBNuM.K1.GG', 21, 'Wanita', 'Surabaya', 'Pecinta kopi susu gula aren dan senja di Tunjungan.', 'http://localhost:3000/uploads/profiles/user_1_1797154792611.jpg', '2026-11-28 03:29:20'),
(2, 'Alya Rahma', 'alya_rahma_2', 'alya@myjodoh.com', '$2b$10$RrcdHB.Yh0WfIS0D8o1kaubNDMMXVDJedX8iKLOTPVnBNuM.K1.GG', 20, 'Wanita', 'Sidoarjo', 'Suka dengerin lagu indie sambil baca novel.', 'http://localhost:3000/uploads/profiles/user_2_1797154828679.jpg', '2026-11-28 03:29:20'),
(3, 'Clarissa Wijaya', 'clarissa_wijaya_3', 'clarissa@myjodoh.com', '$2b$10$RrcdHB.Yh0WfIS0D8o1kaubNDMMXVDJedX8iKLOTPVnBNuM.K1.GG', 22, 'Wanita', 'Surabaya', 'Weekend hunting kuliner hidden gem bareng yuk!', 'http://localhost:3000/uploads/profiles/user_3_1797154855933.jpg', '2026-11-28 03:29:20'),
(4, 'Rey', 'reysagggemink', 'rey@gmail.com', '$2b$10$RrcdHB.Yh0WfIS0D8o1kaubNDMMXVDJedX8iKLOTPVnBNuM.K1.GG', 21, 'Pria', '-', 'Ini adalah aku, Aku adalah ini', 'http://localhost:3000/uploads/profiles/user_4_1796797885965.png', '2026-11-28 05:26:27'),
(101, 'Salsa Nabila', 'salsa_nabila_101', 'salsa@myjodoh.com', '$2b$10$RrcdHB.Yh0WfIS0D8o1kaubNDMMXVDJedX8iKLOTPVnBNuM.K1.GG', 20, 'Wanita', 'Surabaya', 'Mahasiswi semester akhir yang butuh hiburan selain skripsi. Ajak kulineran yuk!', 'http://localhost:3000/uploads/profiles/user_101_1797156226396.jpg', '2026-12-02 04:41:41'),
(102, 'Keira Amanda', 'keiracans', 'keira@myjodoh.com', '$2b$10$RrcdHB.Yh0WfIS0D8o1kaubNDMMXVDJedX8iKLOTPVnBNuM.K1.GG', 22, 'Wanita', 'Sidoarjo', 'Anak desain yang hobi hunting foto estetik dan kulineran pedas!', 'http://localhost:3000/uploads/profiles/user_102_1796799286717.jpg', '2026-12-02 04:41:41'),
(103, 'Tari Anggraini', 'tari_anggraini_103', 'tari@myjodoh.com', '$2b$10$RrcdHB.Yh0WfIS0D8o1kaubNDMMXVDJedX8iKLOTPVnBNuM.K1.GG', 23, 'Wanita', 'Malang', 'Weekend biasanya lari pagi atau nonton film indie. Yuk kenalan!', NULL, '2026-12-02 04:41:41'),
(104, 'Bella Oktavia', 'bella_oktavia_104', 'bella@myjodoh.com', '$2b$10$RrcdHB.Yh0WfIS0D8o1kaubNDMMXVDJedX8iKLOTPVnBNuM.K1.GG', 21, 'Wanita', 'Surabaya', 'Suka seni, pameran lukisan, dan musik akustik. Salam kenal semuanya!', NULL, '2026-12-02 04:41:41'),
(105, 'Dimas Pratama', 'dimas_pratama_105', 'dimas@myjodoh.com', '$2b$10$RrcdHB.Yh0WfIS0D8o1kaubNDMMXVDJedX8iKLOTPVnBNuM.K1.GG', 24, 'Pria', 'Surabaya', 'Software engineer yang lagi belajar masak. Kalau kamu suka musik dan traveling, kita cocok.', 'http://localhost:3000/uploads/profiles/user_105_1797154890429.jpg', '2026-12-02 04:41:41'),
(106, 'Raka Mahendra', 'raka_mahendra_106', 'raka@myjodoh.com', '$2b$10$RrcdHB.Yh0WfIS0D8o1kaubNDMMXVDJedX8iKLOTPVnBNuM.K1.GG', 25, 'Pria', 'Gresik', 'Pecinta kopi hitam, badminton, dan diskusi santai soal teknologi.', 'http://localhost:3000/uploads/profiles/user_106_1797156202864.jpg', '2026-12-02 04:41:41'),
(107, 'Kevin Saputra', 'kevin_saputra_107', 'kevin@myjodoh.com', '$2b$10$RrcdHB.Yh0WfIS0D8o1kaubNDMMXVDJedX8iKLOTPVnBNuM.K1.GG', 23, 'Pria', 'Surabaya', 'Hobi main game, nonton bioskop, dan eksplor tempat makan baru di Surabaya.', 'http://localhost:3000/uploads/profiles/user_107_1797154944776.jpg', '2026-12-02 04:41:41'),
(108, 'Zulfikar Wahyu', 'zulfikar', 'zulfikar@gmail.com', '$2b$10$3NHls0SRc1QHz9O5T/AKAuIBPpwFvYbO/TQcRFwes2YaWn6n7hPUK', 21, 'Pria', 'Tokyo', 'Aku ingin pergi ke isekai', 'http://localhost:3000/uploads/profiles/user_108_1796804310299.jpg', '2026-12-09 07:53:40');

-- --------------------------------------------------------

--
-- Struktur dari tabel `user_interests`
--

CREATE TABLE `user_interests` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `tag_name` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `user_interests`
--

INSERT INTO `user_interests` (`id`, `user_id`, `tag_name`) VALUES
(1, 1, 'Kopi ☕'),
(2, 1, 'Fotografi 📸'),
(3, 2, 'Musik 🎵'),
(4, 2, 'Buku 📚'),
(5, 3, 'Kuliner 🍜'),
(6, 3, 'Film 🎬'),
(12, 101, 'Kuliner'),
(13, 101, 'Fashion'),
(14, 101, 'Film'),
(18, 103, 'Olahraga'),
(19, 103, 'Film'),
(20, 103, 'Musik'),
(21, 104, 'Seni'),
(22, 104, 'Musik'),
(23, 104, 'Fotografi'),
(24, 105, 'Teknologi'),
(25, 105, 'Traveling'),
(26, 105, 'Musik'),
(27, 106, 'Kopi'),
(28, 106, 'Olahraga'),
(29, 106, 'Teknologi'),
(30, 107, 'Game'),
(31, 107, 'Film'),
(32, 107, 'Kuliner'),
(43, 4, 'Kopi'),
(44, 4, 'Traveling'),
(45, 4, 'Olahraga'),
(46, 4, 'Film'),
(47, 4, 'Fotografi'),
(48, 102, 'Fotografi'),
(49, 102, 'Kuliner'),
(50, 102, 'Seni'),
(57, 108, 'Kopi'),
(58, 108, 'Traveling'),
(59, 108, 'Musik'),
(60, 108, 'Kuliner'),
(61, 108, 'Olahraga'),
(62, 108, 'Film');

-- --------------------------------------------------------

--
-- Struktur dari tabel `user_photos`
--

CREATE TABLE `user_photos` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `photo_url` varchar(500) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `user_photos`
--

INSERT INTO `user_photos` (`id`, `user_id`, `photo_url`, `created_at`) VALUES
(1, 4, 'http://localhost:3000/uploads/profiles/user_4_1797151873335.jpg', '2026-12-13 08:51:13'),
(2, 4, 'http://localhost:3000/uploads/profiles/user_4_1797151877752.png', '2026-12-13 08:51:17'),
(3, 4, 'http://localhost:3000/uploads/profiles/user_4_1797151881666.png', '2026-12-13 08:51:21');

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `communities`
--
ALTER TABLE `communities`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_comm_creator` (`creator_id`);

--
-- Indeks untuk tabel `community_members`
--
ALTER TABLE `community_members`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_member` (`community_id`,`user_id`),
  ADD KEY `fk_member_user` (`user_id`);

--
-- Indeks untuk tabel `community_messages`
--
ALTER TABLE `community_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_msg_comm` (`community_id`),
  ADD KEY `fk_msg_sender` (`sender_id`);

--
-- Indeks untuk tabel `matches`
--
ALTER TABLE `matches`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user1_id` (`user1_id`),
  ADD KEY `user2_id` (`user2_id`);

--
-- Indeks untuk tabel `messages`
--
ALTER TABLE `messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `match_id` (`match_id`),
  ADD KEY `sender_id` (`sender_id`);

--
-- Indeks untuk tabel `swipes`
--
ALTER TABLE `swipes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_swipe` (`swiper_id`,`target_id`),
  ADD KEY `target_id` (`target_id`);

--
-- Indeks untuk tabel `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Indeks untuk tabel `user_interests`
--
ALTER TABLE `user_interests`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indeks untuk tabel `user_photos`
--
ALTER TABLE `user_photos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_photos_user_id` (`user_id`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `communities`
--
ALTER TABLE `communities`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT untuk tabel `community_members`
--
ALTER TABLE `community_members`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT untuk tabel `community_messages`
--
ALTER TABLE `community_messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT untuk tabel `matches`
--
ALTER TABLE `matches`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT untuk tabel `messages`
--
ALTER TABLE `messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT untuk tabel `swipes`
--
ALTER TABLE `swipes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=161;

--
-- AUTO_INCREMENT untuk tabel `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=109;

--
-- AUTO_INCREMENT untuk tabel `user_interests`
--
ALTER TABLE `user_interests`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=63;

--
-- AUTO_INCREMENT untuk tabel `user_photos`
--
ALTER TABLE `user_photos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `communities`
--
ALTER TABLE `communities`
  ADD CONSTRAINT `fk_comm_creator` FOREIGN KEY (`creator_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `community_members`
--
ALTER TABLE `community_members`
  ADD CONSTRAINT `fk_member_comm` FOREIGN KEY (`community_id`) REFERENCES `communities` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_member_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `community_messages`
--
ALTER TABLE `community_messages`
  ADD CONSTRAINT `fk_msg_comm` FOREIGN KEY (`community_id`) REFERENCES `communities` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_msg_sender` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `matches`
--
ALTER TABLE `matches`
  ADD CONSTRAINT `matches_ibfk_1` FOREIGN KEY (`user1_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `matches_ibfk_2` FOREIGN KEY (`user2_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`match_id`) REFERENCES `matches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `messages_ibfk_2` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `swipes`
--
ALTER TABLE `swipes`
  ADD CONSTRAINT `swipes_ibfk_1` FOREIGN KEY (`swiper_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `swipes_ibfk_2` FOREIGN KEY (`target_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `user_interests`
--
ALTER TABLE `user_interests`
  ADD CONSTRAINT `user_interests_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
