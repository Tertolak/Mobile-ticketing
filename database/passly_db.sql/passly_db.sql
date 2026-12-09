-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 09, 2026 at 10:52 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `passly_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `bookings`
--

CREATE TABLE `bookings` (
  `id` int(11) NOT NULL,
  `booking_code` varchar(50) NOT NULL,
  `invoice_number` varchar(50) NOT NULL,
  `customer_name` varchar(100) NOT NULL,
  `payment_method` varchar(50) NOT NULL,
  `total_amount` int(11) NOT NULL,
  `items_json` longtext NOT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'CONFIRMED',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `events`
--

CREATE TABLE `events` (
  `id` varchar(50) NOT NULL,
  `title` varchar(150) NOT NULL,
  `category` varchar(50) NOT NULL,
  `sub_category` varchar(50) NOT NULL,
  `venue` varchar(150) NOT NULL,
  `location` varchar(150) NOT NULL,
  `date_label` varchar(100) NOT NULL,
  `price` int(11) NOT NULL,
  `showtimes_json` text DEFAULT NULL,
  `packages_json` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `events`
--

INSERT INTO `events` (`id`, `title`, `category`, `sub_category`, `venue`, `location`, `date_label`, `price`, `showtimes_json`, `packages_json`) VALUES
('bio-1', 'Evil Dead Burn', 'Entertainment', 'Bioskop', 'The Premiere  Plaza Senayan XXI', 'Jakarta Pusat', 'Hari Ini', 150000, '[\"13:15\", \"16:00\", \"18:45\", \"21:30\"]', NULL),
('bio-2', 'The Summer I Turned Pretty: The Movie', 'Entertainment', 'Bioskop', 'The Premiere  Kota Kasablanka XXI', 'Jakarta Selatan', 'Hari Ini', 150000, '[\"12:30\", \"15:15\", \"18:00\", \"20:45\"]', NULL),
('f1-gb-2026', 'British Grand Prix 2026', 'Sport', 'F1', 'Silverstone Circuit', 'Silverstone, England', 'Fri - Sun, 03 - 05 Jul 2026', 7200000, NULL, '{\"Grandstand (3-Day Abbey Grandstand)\": 7200000, \"Formula 1 Paddock Club\": 35000000, \"F1 Experiences (Ultimate VIP + Paddock, Pit Walk & Garage Tour)\": 52000000}'),
('f1-it-2026', 'Italian Grand Prix 2026', 'Sport', 'F1', 'Autodromo Nazionale Monza', 'Monza, Italy', 'Fri - Sun, 04 - 06 Sep 2026', 6500000, NULL, '{\"Grandstand (3-Day Retiffilo Grandstand)\": 6500000, \"Formula 1 Paddock Club\": 32000000, \"F1 Experiences (Ultimate VIP + Paddock, Track & Garage Tour)\": 49000000}'),
('f1-sg-2026', 'Singapore Grand Prix 2026', 'Sport', 'F1', 'Marina Bay Street Circuit', 'Marina Bay, Singapore', 'Fri - Sun, 18 - 20 Sep 2026', 8500000, NULL, '{\"Grandstand (3-Day Pit Grandstand)\": 8500000, \"Formula 1 Paddock Club\": 38000000, \"F1 Experiences (Ultimate VIP + Paddock, Pit Walk & Garage Tour)\": 58000000}'),
('konser-coldplay', 'Coldplay: Music of the Spheres World Tour', 'Entertainment', 'Konser', 'Gelora Bung Karno Main Stadium', 'Jakarta Pusat', '15 Nov 2026', 2500000, NULL, NULL),
('konser-olivia', 'Olivia Rodrigo: GUTS World Tour', 'Entertainment', 'Konser', 'ICE BSD Hall 5-6', 'Tangerang', '12 Des 2026', 1850000, NULL, NULL),
('konser-taylor', 'Taylor Swift | The Eras Tour', 'Entertainment', 'Konser', 'National Stadium (Kallang)', 'Singapore', '28 Nov 2026', 3200000, NULL, NULL),
('sport-wc-2026', 'FIFA World Cup 2026', 'Sport', 'Sepak Bola', 'MetLife Stadium', 'New York / New Jersey, USA', '19 Jul 2026', 4200000, NULL, NULL),
('sport-wmb-2026', 'The Championships, Wimbledon 2026', 'Sport', 'Tenis', 'Centre Court, All England Club', 'Wimbledon, London', '12 Jul 2026', 3800000, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `user`
--

CREATE TABLE `user` (
  `id` varchar(50) NOT NULL,
  `name` varchar(100) NOT NULL,
  `username` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('user','admin') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user`
--

INSERT INTO `user` (`id`, `name`, `username`, `password`, `role`, `created_at`) VALUES
('Admin1', 'Annisa Nur Qalbi', 'annisa', 'admin110', 'admin', '2026-12-02 05:09:15'),
('Admin2', 'Ibrahim Abdillah', 'baim', 'admin115', 'admin', '2026-12-02 05:09:15'),
('Admin3', 'Ferdiansa', 'ferdi', 'admin117', 'admin', '2026-12-02 05:09:15'),
('USR-1796352802', 'nasyaoctarianti', 'nasya', 'No3', 'user', '2026-12-04 02:53:22');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `booking_code` (`booking_code`),
  ADD UNIQUE KEY `invoice_number` (`invoice_number`);

--
-- Indexes for table `events`
--
ALTER TABLE `events`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `user`
--
ALTER TABLE `user`
  ADD UNIQUE KEY `id` (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bookings`
--
ALTER TABLE `bookings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
