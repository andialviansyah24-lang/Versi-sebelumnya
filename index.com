<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sistem Absensi Karyawan</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/qrcode@1.5.3/build/qrcode.min.js"></script>
    <style>
        body {
            box-sizing: border-box;
        }
        .scan-button {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            transition: all 0.3s ease;
        }
        .scan-button:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 25px rgba(102, 126, 234, 0.3);
        }
        .admin-card {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
        }
        .profile-gradient {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
        }
    </style>
</head>
<body class="bg-gradient-to-br from-blue-50 to-indigo-100 min-h-screen">
    <!-- Login Page -->
    <div id="loginPage" class="min-h-screen flex items-center justify-center p-4">
        <div class="bg-white rounded-2xl shadow-xl w-full max-w-md p-8">
            <div class="text-center mb-8">
                <div class="w-20 h-20 bg-gradient-to-r from-blue-500 to-purple-600 rounded-full mx-auto mb-4 flex items-center justify-center">
                    <svg class="w-10 h-10 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"></path>
                    </svg>
                </div>
                <h1 class="text-2xl font-bold text-gray-800">Sistem Absensi</h1>
                <p class="text-gray-600 mt-2">Masuk ke akun Anda</p>
            </div>
            
            <form id="loginForm" class="space-y-6">
                <div>
                    <label for="email" class="block text-sm font-medium text-gray-700 mb-2">Email</label>
                    <input type="email" id="email" required class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all">
                </div>
                
                <div>
                    <label for="password" class="block text-sm font-medium text-gray-700 mb-2">Password</label>
                    <input type="password" id="password" required class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all">
                </div>
                
                <button type="submit" class="w-full bg-gradient-to-r from-blue-500 to-purple-600 text-white py-3 rounded-lg font-semibold hover:from-blue-600 hover:to-purple-700 transition-all transform hover:scale-105">
                    Masuk
                </button>
                
                <div class="text-center">
                    <a href="#" class="text-blue-600 hover:text-blue-800 text-sm font-medium">Lupa password?</a>
                </div>
            </form>
        </div>
    </div>

    <!-- Employee Dashboard -->
    <div id="employeePage" class="hidden min-h-screen">
        <!-- Header -->
        <header class="bg-white shadow-sm p-4">
            <div class="flex justify-between items-center">
                <div>
                    <h1 class="text-xl font-bold text-gray-800">Dashboard Karyawan</h1>
                    <p class="text-gray-600 text-sm" id="currentDate"></p>
                </div>
                <button onclick="logout()" class="text-red-600 hover:text-red-800">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path>
                    </svg>
                </button>
            </div>
        </header>

        <div class="p-4 space-y-6">
            <!-- Profile Card -->
            <div class="profile-gradient rounded-2xl p-6 text-white">
                <div class="flex items-center justify-between">
                    <div class="flex items-center space-x-4">
                        <div class="relative">
                            <img id="profileImage" src="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='white'%3E%3Cpath d='M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z'/%3E%3C/svg%3E" 
                                 class="w-16 h-16 rounded-full object-cover border-2 border-white border-opacity-30">
                            <button onclick="changeProfilePicture()" class="absolute -bottom-1 -right-1 w-6 h-6 bg-white bg-opacity-20 rounded-full flex items-center justify-center hover:bg-opacity-30 transition-all">
                                <svg class="w-3 h-3" fill="currentColor" viewBox="0 0 24 24">
                                    <path d="M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04c.39-.39.39-1.02 0-1.41l-2.34-2.34c-.39-.39-1.02-.39-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/>
                                </svg>
                            </button>
                        </div>
                        <div>
                            <h2 class="text-xl font-bold" id="userName">Karyawan</h2>
                            <p class="opacity-90" id="userEmail">user@company.com</p>
                        </div>
                    </div>
                    <div class="flex flex-col space-y-2">
                        <button onclick="showProfileModal()" class="text-white hover:text-blue-200 transition-all">
                            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
                            </svg>
                        </button>
                        <button onclick="logout()" class="text-white hover:text-red-200 transition-all">
                            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path>
                            </svg>
                        </button>
                    </div>
                </div>
            </div>

            <!-- Attendance Buttons -->
            <div class="grid grid-cols-1 gap-4">
                <button onclick="showAuthenticatorModal('masuk')" class="scan-button text-white p-6 rounded-2xl flex items-center justify-center space-x-3">
                    <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"></path>
                    </svg>
                    <span class="text-lg font-semibold">Absen Masuk</span>
                </button>

                <!-- Break Buttons - will be shown based on shift -->
                <div id="breakButtons" class="space-y-3">
                    <!-- Break buttons will be populated by JavaScript based on selected shift -->
                </div>

                <button id="finishWorkButton" onclick="handleFinishWork()" class="bg-gradient-to-r from-green-400 to-blue-500 text-white p-6 rounded-2xl flex items-center justify-center space-x-3 hover:from-green-500 hover:to-blue-600 transition-all transform hover:scale-105">
                    <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                    </svg>
                    <span class="text-lg font-semibold">Selesai Kerja</span>
                </button>

                <button onclick="showLeaveRequestModal()" class="bg-gradient-to-r from-indigo-400 to-purple-500 text-white p-6 rounded-2xl flex items-center justify-center space-x-3 hover:from-indigo-500 hover:to-purple-600 transition-all transform hover:scale-105">
                    <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3a2 2 0 012-2h4a2 2 0 012 2v4m-6 9l2 2 4-4m6-2a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                    </svg>
                    <span class="text-lg font-semibold">Request Libur</span>
                </button>
            </div>

            <!-- Schedule Card -->
            <div class="bg-white rounded-2xl p-6 shadow-lg">
                <div class="flex justify-between items-center mb-4">
                    <h3 class="text-lg font-bold text-gray-800">Jadwal Kerja</h3>
                    <button onclick="showEmployeeScheduleModal()" class="text-blue-600 hover:text-blue-800 text-sm font-medium">
                        Lihat Semua Jadwal
                    </button>
                </div>
                
                <!-- Today's Schedule -->
                <div class="mb-6 p-4 bg-blue-50 rounded-lg">
                    <h4 class="font-semibold text-blue-800 mb-2">Jadwal Hari Ini</h4>
                    <div id="todaySchedule" class="text-sm text-blue-700">
                        <!-- Today's schedule will be populated by JavaScript -->
                    </div>
                </div>

                <!-- Current Schedule Display -->
                <div id="currentScheduleDisplay" class="space-y-3">
                    <!-- Current schedule will be populated by JavaScript -->
                </div>
            </div>

            <!-- Settings Section -->
            <div id="settingsSection" class="hidden bg-white rounded-2xl p-6 shadow-lg">
                <h3 class="text-lg font-bold text-gray-800 mb-6">Pengaturan Sistem</h3>
                
                <!-- Logo Settings -->
                <div class="mb-8 p-6 bg-gray-50 rounded-lg">
                    <h4 class="text-md font-bold text-gray-800 mb-4">Logo Website</h4>
                    <div class="flex items-center space-x-4 mb-4">
                        <div class="w-20 h-20 bg-gradient-to-r from-blue-500 to-purple-600 rounded-full flex items-center justify-center">
                            <svg id="currentLogo" class="w-10 h-10 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"></path>
                            </svg>
                        </div>
                        <div>
                            <p class="text-sm text-gray-600 mb-2">Logo saat ini</p>
                            <input type="file" id="logoUpload" accept="image/*" class="hidden">
                            <button onclick="document.getElementById('logoUpload').click()" class="bg-blue-500 text-white px-4 py-2 rounded-lg text-sm hover:bg-blue-600 transition-all">
                                Ubah Logo
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Background Settings -->
                <div class="mb-8 p-6 bg-gray-50 rounded-lg">
                    <h4 class="text-md font-bold text-gray-800 mb-4">Background Website</h4>
                    <div class="grid grid-cols-2 md:grid-cols-4 gap-3 mb-4">
                        <button onclick="changeBackground('gradient-blue')" class="h-16 bg-gradient-to-br from-blue-50 to-indigo-100 rounded-lg border-2 border-transparent hover:border-blue-500 transition-all">
                            <span class="text-xs text-gray-600">Blue</span>
                        </button>
                        <button onclick="changeBackground('gradient-green')" class="h-16 bg-gradient-to-br from-green-50 to-emerald-100 rounded-lg border-2 border-transparent hover:border-green-500 transition-all">
                            <span class="text-xs text-gray-600">Green</span>
                        </button>
                        <button onclick="changeBackground('gradient-purple')" class="h-16 bg-gradient-to-br from-purple-50 to-pink-100 rounded-lg border-2 border-transparent hover:border-purple-500 transition-all">
                            <span class="text-xs text-gray-600">Purple</span>
                        </button>
                        <button onclick="changeBackground('gradient-orange')" class="h-16 bg-gradient-to-br from-orange-50 to-red-100 rounded-lg border-2 border-transparent hover:border-orange-500 transition-all">
                            <span class="text-xs text-gray-600">Orange</span>
                        </button>
                    </div>
                    <div class="flex space-x-3">
                        <input type="color" id="bgColorPicker" class="w-12 h-10 rounded border">
                        <button onclick="applyCustomBackground()" class="bg-purple-500 text-white px-4 py-2 rounded-lg text-sm hover:bg-purple-600 transition-all">
                            Terapkan Warna Custom
                        </button>
                    </div>
                </div>

                <!-- Export Data -->
                <div class="p-6 bg-gray-50 rounded-lg">
                    <h4 class="text-md font-bold text-gray-800 mb-4">Export Data</h4>
                    <div class="flex flex-wrap gap-3">
                        <button onclick="exportToExcel()" class="bg-green-500 text-white px-6 py-3 rounded-lg font-semibold hover:bg-green-600 transition-all flex items-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                            </svg>
                            <span>Export Excel</span>
                        </button>
                        <button onclick="exportToPDF()" class="bg-red-500 text-white px-6 py-3 rounded-lg font-semibold hover:bg-red-600 transition-all flex items-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path>
                            </svg>
                            <span>Export PDF</span>
                        </button>
                        <button onclick="exportAllData()" class="bg-blue-500 text-white px-6 py-3 rounded-lg font-semibold hover:bg-blue-600 transition-all flex items-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16v1a3 3 0 003 3h10a3 3 0 003-3v-1m-4-4l-4 4m0 0l-4-4m4 4V4"></path>
                            </svg>
                            <span>Export Semua Data</span>
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Admin Panel -->
    <div id="adminPage" class="hidden min-h-screen">
        <!-- Admin Header -->
        <header class="admin-card text-white p-4">
            <div class="flex justify-between items-center">
                <div class="flex items-center space-x-4">
                    <div class="relative">
                        <img id="adminProfileImage" src="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='white'%3E%3Cpath d='M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z'/%3E%3C/svg%3E" 
                             class="w-12 h-12 rounded-full object-cover border-2 border-white border-opacity-30">
                        <button onclick="showAdminProfileModal()" class="absolute -bottom-1 -right-1 w-5 h-5 bg-white bg-opacity-20 rounded-full flex items-center justify-center hover:bg-opacity-30 transition-all">
                            <svg class="w-2.5 h-2.5" fill="currentColor" viewBox="0 0 24 24">
                                <path d="M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04c.39-.39.39-1.02 0-1.41l-2.34-2.34c-.39-.39-1.02-.39-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/>
                            </svg>
                        </button>
                    </div>
                    <div>
                        <h1 class="text-xl font-bold" id="adminName">Administrator</h1>
                        <p class="opacity-90 text-sm" id="adminEmail">admin@gmail.com</p>
                    </div>
                </div>
                <div class="flex items-center space-x-3">
                    <button onclick="showAdminSettings()" class="text-white hover:text-blue-200 transition-all" title="Settings">
                        <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z"></path>
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path>
                        </svg>
                    </button>
                    <button onclick="showAdminProfileModal()" class="text-white hover:text-blue-200 transition-all" title="Profil Admin">
                        <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
                        </svg>
                    </button>
                    <button onclick="logout()" class="text-white hover:text-red-200 transition-all" title="Logout">
                        <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path>
                        </svg>
                    </button>
                </div>
            </div>
        </header>

        <div class="p-4 space-y-6">
            <!-- Admin Navigation -->
            <div class="flex space-x-1 bg-white rounded-lg p-2 overflow-x-auto">
                <button onclick="showAdminSection('attendance')" id="attendanceTab" class="flex-1 py-2 px-3 rounded-md bg-blue-500 text-white font-medium text-xs whitespace-nowrap">
                    Data Absensi
                </button>
                <button onclick="showAdminSection('schedule')" id="scheduleTab" class="flex-1 py-2 px-3 rounded-md text-gray-600 font-medium text-xs whitespace-nowrap">
                    Jadwal
                </button>
                <button onclick="showAdminSection('employees')" id="employeesTab" class="flex-1 py-2 px-3 rounded-md text-gray-600 font-medium text-xs whitespace-nowrap">
                    Karyawan
                </button>
                <button onclick="showAdminSection('leaves')" id="leavesTab" class="flex-1 py-2 px-3 rounded-md text-gray-600 font-medium text-xs whitespace-nowrap">
                    Request Libur
                </button>
                <button onclick="showAdminSection('barcode')" id="barcodeTab" class="flex-1 py-2 px-3 rounded-md text-gray-600 font-medium text-xs whitespace-nowrap">
                    Authenticator
                </button>
                <button onclick="showAdminSection('settings')" id="settingsTab" class="flex-1 py-2 px-3 rounded-md text-gray-600 font-medium text-xs whitespace-nowrap">
                    Settings
                </button>
            </div>

            <!-- Attendance Data Section -->
            <div id="attendanceSection" class="bg-white rounded-2xl p-6 shadow-lg">
                <h3 class="text-lg font-bold text-gray-800 mb-4">Data Absensi Karyawan</h3>
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead>
                            <tr class="border-b">
                                <th class="text-left py-2">Karyawan</th>
                                <th class="text-left py-2">Tanggal</th>
                                <th class="text-left py-2">Masuk</th>
                                <th class="text-left py-2">Istirahat</th>
                                <th class="text-left py-2">Selesai</th>
                            </tr>
                        </thead>
                        <tbody id="attendanceData">
                            <!-- Data will be populated by JavaScript -->
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Schedule Management Section -->
            <div id="scheduleSection" class="hidden bg-white rounded-2xl p-6 shadow-lg">
                <div class="flex justify-between items-center mb-6">
                    <h3 class="text-lg font-bold text-gray-800">Kelola Jadwal Karyawan</h3>
                    <div class="flex space-x-3">
                        <button onclick="showBulkScheduleForm()" class="bg-gradient-to-r from-blue-500 to-purple-600 text-white px-4 py-2 rounded-lg font-semibold hover:from-blue-600 hover:to-purple-700 transition-all flex items-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path>
                            </svg>
                            <span>Buat Jadwal Massal</span>
                        </button>
                        <button onclick="exportScheduleToPDF()" class="bg-gradient-to-r from-green-500 to-teal-600 text-white px-4 py-2 rounded-lg font-semibold hover:from-green-600 hover:to-teal-700 transition-all flex items-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path>
                            </svg>
                            <span>Export PDF</span>
                        </button>
                    </div>
                </div>

                <!-- Excel-Style Schedule Form -->
                <div id="bulkScheduleForm" class="hidden mb-6 p-6 bg-gray-50 rounded-lg">
                    <h4 class="text-md font-bold text-gray-800 mb-4">Buat Jadwal Karyawan (Format Excel)</h4>
                    
                    <div class="mb-4 p-4 bg-blue-50 rounded-lg">
                        <h5 class="font-semibold text-blue-800 mb-2">Periode Jadwal: 10 Hari Kedepan</h5>
                        <p class="text-sm text-blue-700" id="scheduleRangeInfo">
                            <!-- Date range will be populated by JavaScript -->
                        </p>
                    </div>
                    
                    <form id="bulkScheduleFormElement" class="space-y-4">
                        <div class="overflow-x-auto bg-white rounded-lg border">
                            <table class="w-full text-sm" id="scheduleTable">
                                <thead class="bg-gray-100">
                                    <tr>
                                        <th class="text-left py-3 px-4 font-semibold border-r">Nama Karyawan</th>
                                        <th class="text-left py-3 px-4 font-semibold border-r">Jabatan</th>
                                        <!-- Date columns will be generated by JavaScript -->
                                    </tr>
                                </thead>
                                <tbody id="scheduleTableBody">
                                    <!-- Employee rows will be generated by JavaScript -->
                                </tbody>
                            </table>
                        </div>
                        
                        <div class="bg-yellow-50 p-4 rounded-lg">
                            <h5 class="font-semibold text-yellow-800 mb-2">Keterangan Shift:</h5>
                            <div class="grid grid-cols-2 md:grid-cols-4 gap-2 text-sm text-yellow-700">
                                <div><strong>S1:</strong> Shift 1 (07:30-15:00)</div>
                                <div><strong>S2:</strong> Shift 2 (14:30-21:30)</div>
                                <div><strong>FT:</strong> Full Time (08:00-21:30)</div>
                                <div><strong>L:</strong> Libur</div>
                            </div>
                        </div>
                        
                        <div class="flex space-x-3">
                            <button type="submit" class="bg-gradient-to-r from-green-500 to-teal-600 text-white px-6 py-2 rounded-lg font-semibold hover:from-green-600 hover:to-teal-700 transition-all">
                                Simpan Semua Jadwal
                            </button>
                            <button type="button" onclick="clearAllSchedules()" class="bg-yellow-500 text-white px-6 py-2 rounded-lg font-semibold hover:bg-yellow-600 transition-all">
                                Kosongkan Semua
                            </button>
                            <button type="button" onclick="hideBulkScheduleForm()" class="bg-gray-500 text-white px-6 py-2 rounded-lg font-semibold hover:bg-gray-600 transition-all">
                                Batal
                            </button>
                        </div>
                    </form>
                </div>

                <!-- Admin Schedule View Options -->
                <div class="mb-6 flex space-x-3">
                    <button onclick="showAdminScheduleList()" id="listViewBtn" class="bg-blue-500 text-white px-4 py-2 rounded-lg font-semibold hover:bg-blue-600 transition-all">
                        Tampilan List
                    </button>
                    <button onclick="showAdminScheduleExcel()" id="excelViewBtn" class="bg-gray-500 text-white px-4 py-2 rounded-lg font-semibold hover:bg-gray-600 transition-all">
                        Tampilan Excel
                    </button>
                </div>

                <!-- List View Schedule Table -->
                <div id="adminScheduleListView" class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead>
                            <tr class="border-b bg-gray-50">
                                <th class="text-left py-3 px-2">Nama</th>
                                <th class="text-left py-3 px-2">Bulan</th>
                                <th class="text-left py-3 px-2">Tanggal</th>
                                <th class="text-left py-3 px-2">Hari</th>
                                <th class="text-left py-3 px-2">Jabatan</th>
                                <th class="text-left py-3 px-2">Keterangan</th>
                                <th class="text-left py-3 px-2">Aksi</th>
                            </tr>
                        </thead>
                        <tbody id="scheduleTableBody">
                            <!-- Schedule data will be populated by JavaScript -->
                        </tbody>
                    </table>
                </div>

                <!-- Excel View Schedule Table -->
                <div id="adminScheduleExcelView" class="hidden">
                    <div class="mb-4 p-4 bg-blue-50 rounded-lg">
                        <h5 class="font-semibold text-blue-800 mb-2">Periode Jadwal Admin: 10 Hari Kedepan</h5>
                        <p class="text-sm text-blue-700" id="adminScheduleRangeInfo">
                            <!-- Date range will be populated by JavaScript -->
                        </p>
                    </div>
                    
                    <div class="overflow-x-auto bg-white rounded-lg border">
                        <table class="w-full text-sm" id="adminScheduleExcelTable">
                            <thead class="bg-gray-100">
                                <tr>
                                    <th class="text-left py-3 px-4 font-semibold border-r sticky left-0 bg-gray-100 z-10">Nama Karyawan</th>
                                    <th class="text-left py-3 px-4 font-semibold border-r sticky left-32 bg-gray-100 z-10">Jabatan</th>
                                    <!-- Date columns will be generated by JavaScript -->
                                </tr>
                            </thead>
                            <tbody id="adminScheduleExcelBody">
                                <!-- Employee rows will be generated by JavaScript -->
                            </tbody>
                        </table>
                    </div>
                    
                    <div class="mt-4 bg-yellow-50 p-4 rounded-lg">
                        <h5 class="font-semibold text-yellow-800 mb-2">Keterangan Shift:</h5>
                        <div class="grid grid-cols-2 md:grid-cols-4 gap-2 text-sm text-yellow-700">
                            <div><strong>S1:</strong> Shift 1 (07:30-15:00)</div>
                            <div><strong>S2:</strong> Shift 2 (14:30-21:30)</div>
                            <div><strong>FT:</strong> Full Time (08:00-21:30)</div>
                            <div><strong>L:</strong> Libur</div>
                        </div>
                        <p class="text-xs text-yellow-600 mt-2">Klik pada sel jadwal untuk mengedit langsung</p>
                    </div>
                </div>
            </div>

            <!-- Leave Requests Section -->
            <div id="leavesSection" class="hidden bg-white rounded-2xl p-6 shadow-lg">
                <h3 class="text-lg font-bold text-gray-800 mb-4">Request Libur Karyawan</h3>
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead>
                            <tr class="border-b">
                                <th class="text-left py-2">Karyawan</th>
                                <th class="text-left py-2">Tanggal</th>
                                <th class="text-left py-2">Alasan</th>
                                <th class="text-left py-2">Status</th>
                                <th class="text-left py-2">Aksi</th>
                            </tr>
                        </thead>
                        <tbody id="leaveRequestsData">
                            <!-- Data will be populated by JavaScript -->
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Employee Management Section -->
            <div id="employeesSection" class="hidden bg-white rounded-2xl p-6 shadow-lg">
                <div class="flex justify-between items-center mb-6">
                    <h3 class="text-lg font-bold text-gray-800">Kelola Data Karyawan</h3>
                    <button onclick="showAddEmployeeForm()" class="bg-gradient-to-r from-blue-500 to-purple-600 text-white px-4 py-2 rounded-lg font-semibold hover:from-blue-600 hover:to-purple-700 transition-all flex items-center space-x-2">
                        <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path>
                        </svg>
                        <span>Tambah Karyawan</span>
                    </button>
                </div>

                <!-- Add Employee Form -->
                <div id="addEmployeeForm" class="hidden mb-6 p-6 bg-gray-50 rounded-lg">
                    <h4 class="text-md font-bold text-gray-800 mb-4">Tambah Karyawan Baru</h4>
                    <form id="employeeForm" class="space-y-4">
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                            <div>
                                <label for="empFullName" class="block text-sm font-medium text-gray-700 mb-2">Nama Lengkap</label>
                                <input type="text" id="empFullName" required class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                            </div>
                            <div>
                                <label for="empEmail" class="block text-sm font-medium text-gray-700 mb-2">Email</label>
                                <input type="email" id="empEmail" required class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                            </div>
                            <div>
                                <label for="empPhone" class="block text-sm font-medium text-gray-700 mb-2">Nomor Telepon</label>
                                <input type="tel" id="empPhone" required class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                            </div>
                            <div>
                                <label for="empPosition" class="block text-sm font-medium text-gray-700 mb-2">Jabatan</label>
                                <input type="text" id="empPosition" required class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                            </div>
                            <div class="md:col-span-2">
                                <label for="empAddress" class="block text-sm font-medium text-gray-700 mb-2">Alamat</label>
                                <textarea id="empAddress" required rows="3" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500"></textarea>
                            </div>
                            <div>
                                <label for="empPassword" class="block text-sm font-medium text-gray-700 mb-2">Password</label>
                                <input type="password" id="empPassword" required class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                            </div>
                            <div>
                                <label for="empConfirmPassword" class="block text-sm font-medium text-gray-700 mb-2">Konfirmasi Password</label>
                                <input type="password" id="empConfirmPassword" required class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                            </div>
                        </div>
                        <div class="flex space-x-3">
                            <button type="submit" class="bg-gradient-to-r from-green-500 to-teal-600 text-white px-6 py-2 rounded-lg font-semibold hover:from-green-600 hover:to-teal-700 transition-all">
                                Simpan
                            </button>
                            <button type="button" onclick="hideAddEmployeeForm()" class="bg-gray-500 text-white px-6 py-2 rounded-lg font-semibold hover:bg-gray-600 transition-all">
                                Batal
                            </button>
                        </div>
                    </form>
                </div>

                <!-- Employee List -->
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead>
                            <tr class="border-b">
                                <th class="text-left py-2">Nama</th>
                                <th class="text-left py-2">Email</th>
                                <th class="text-left py-2">Jabatan</th>
                                <th class="text-left py-2">Telepon</th>
                                <th class="text-left py-2">Aksi</th>
                            </tr>
                        </thead>
                        <tbody id="employeeList">
                            <!-- Employee data will be populated by JavaScript -->
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Google Authenticator Setup Section -->
            <div id="barcodeSection" class="hidden bg-white rounded-2xl p-6 shadow-lg">
                <h3 class="text-lg font-bold text-gray-800 mb-4">Setup Google Authenticator</h3>
                <p class="text-gray-600 mb-6">Scan QR code ini dengan Google Authenticator untuk setup absensi</p>
                
                <div class="text-center mb-6">
                    <div class="bg-gray-50 p-8 rounded-lg inline-block">
                        <div id="qrcode" class="mx-auto mb-4"></div>
                        <p class="text-sm text-gray-600 font-mono">Secret: JBSWY3DPEHPK3PXP</p>
                        <p class="text-xs text-gray-500 mt-2">Sistem Absensi Karyawan</p>
                    </div>
                </div>

                <div class="bg-blue-50 p-4 rounded-lg mb-6">
                    <h4 class="font-semibold text-blue-800 mb-2">Cara Setup:</h4>
                    <ol class="text-sm text-blue-700 space-y-1">
                        <li>1. Download Google Authenticator di ponsel Anda</li>
                        <li>2. Buka aplikasi dan pilih "Scan QR Code"</li>
                        <li>3. Scan QR code di atas</li>
                        <li>4. Akun "Sistem Absensi" akan muncul di aplikasi</li>
                        <li>5. Gunakan kode 6 digit untuk absensi</li>
                    </ol>
                </div>

                <div class="bg-yellow-50 p-4 rounded-lg mb-6">
                    <h4 class="font-semibold text-yellow-800 mb-2">Kode Demo untuk Testing:</h4>
                    <div class="grid grid-cols-3 gap-2 text-sm">
                        <span class="bg-white px-3 py-2 rounded font-mono text-center">123456</span>
                        <span class="bg-white px-3 py-2 rounded font-mono text-center">654321</span>
                        <span class="bg-white px-3 py-2 rounded font-mono text-center">111111</span>
                    </div>
                    <p class="text-xs text-yellow-700 mt-2">Gunakan salah satu kode di atas untuk testing sistem</p>
                </div>

                <div class="flex flex-col sm:flex-row gap-4 justify-center">
                    <button onclick="downloadQRCode()" class="bg-gradient-to-r from-blue-500 to-purple-600 text-white px-6 py-3 rounded-lg font-semibold hover:from-blue-600 hover:to-purple-700 transition-all flex items-center justify-center space-x-2">
                        <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                        </svg>
                        <span>Download QR</span>
                    </button>
                    <button onclick="printQRCode()" class="bg-gradient-to-r from-green-500 to-teal-600 text-white px-6 py-3 rounded-lg font-semibold hover:from-green-600 hover:to-teal-700 transition-all flex items-center justify-center space-x-2">
                        <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 17h2a2 2 0 002-2v-4a2 2 0 00-2-2H5a2 2 0 00-2 2v4a2 2 0 002 2h2m2 4h6a2 2 0 002-2v-4a2 2 0 00-2-2H9a2 2 0 00-2 2v4a2 2 0 002 2zm8-12V5a2 2 0 00-2-2H9a2 2 0 00-2 2v4h10z"></path>
                        </svg>
                        <span>Print QR</span>
                    </button>
                </div>
            </div>

            <!-- Settings Section -->
            <div id="settingsSection" class="hidden bg-white rounded-2xl p-6 shadow-lg">
                <h3 class="text-lg font-bold text-gray-800 mb-6">Pengaturan Sistem</h3>
                
                <!-- Logo Settings -->
                <div class="mb-8 p-6 bg-gray-50 rounded-lg">
                    <h4 class="text-md font-bold text-gray-800 mb-4">Logo Website</h4>
                    <div class="flex items-center space-x-4 mb-4">
                        <div class="w-20 h-20 bg-gradient-to-r from-blue-500 to-purple-600 rounded-full flex items-center justify-center">
                            <svg id="currentLogo" class="w-10 h-10 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"></path>
                            </svg>
                        </div>
                        <div>
                            <p class="text-sm text-gray-600 mb-2">Logo saat ini</p>
                            <input type="file" id="logoUpload" accept="image/*" class="hidden">
                            <button onclick="document.getElementById('logoUpload').click()" class="bg-blue-500 text-white px-4 py-2 rounded-lg text-sm hover:bg-blue-600 transition-all">
                                Ubah Logo
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Background Settings -->
                <div class="mb-8 p-6 bg-gray-50 rounded-lg">
                    <h4 class="text-md font-bold text-gray-800 mb-4">Background Website</h4>
                    <div class="grid grid-cols-2 md:grid-cols-4 gap-3 mb-4">
                        <button onclick="changeBackground('gradient-blue')" class="h-16 bg-gradient-to-br from-blue-50 to-indigo-100 rounded-lg border-2 border-transparent hover:border-blue-500 transition-all">
                            <span class="text-xs text-gray-600">Blue</span>
                        </button>
                        <button onclick="changeBackground('gradient-green')" class="h-16 bg-gradient-to-br from-green-50 to-emerald-100 rounded-lg border-2 border-transparent hover:border-green-500 transition-all">
                            <span class="text-xs text-gray-600">Green</span>
                        </button>
                        <button onclick="changeBackground('gradient-purple')" class="h-16 bg-gradient-to-br from-purple-50 to-pink-100 rounded-lg border-2 border-transparent hover:border-purple-500 transition-all">
                            <span class="text-xs text-gray-600">Purple</span>
                        </button>
                        <button onclick="changeBackground('gradient-orange')" class="h-16 bg-gradient-to-br from-orange-50 to-red-100 rounded-lg border-2 border-transparent hover:border-orange-500 transition-all">
                            <span class="text-xs text-gray-600">Orange</span>
                        </button>
                    </div>
                    <div class="flex space-x-3">
                        <input type="color" id="bgColorPicker" class="w-12 h-10 rounded border">
                        <button onclick="applyCustomBackground()" class="bg-purple-500 text-white px-4 py-2 rounded-lg text-sm hover:bg-purple-600 transition-all">
                            Terapkan Warna Custom
                        </button>
                    </div>
                </div>

                <!-- Export Data -->
                <div class="p-6 bg-gray-50 rounded-lg">
                    <h4 class="text-md font-bold text-gray-800 mb-4">Export Data</h4>
                    <div class="flex flex-wrap gap-3">
                        <button onclick="exportToExcel()" class="bg-green-500 text-white px-6 py-3 rounded-lg font-semibold hover:bg-green-600 transition-all flex items-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                            </svg>
                            <span>Export Excel</span>
                        </button>
                        <button onclick="exportToPDF()" class="bg-red-500 text-white px-6 py-3 rounded-lg font-semibold hover:bg-red-600 transition-all flex items-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path>
                            </svg>
                            <span>Export PDF</span>
                        </button>
                        <button onclick="exportAllData()" class="bg-blue-500 text-white px-6 py-3 rounded-lg font-semibold hover:bg-blue-600 transition-all flex items-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16v1a3 3 0 003 3h10a3 3 0 003-3v-1m-4-4l-4 4m0 0l-4-4m4 4V4"></path>
                            </svg>
                            <span>Export Semua Data</span>
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Success Modal -->
    <div id="successModal" class="hidden fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
        <div class="bg-white rounded-2xl p-6 max-w-sm w-full text-center">
            <div class="w-16 h-16 bg-green-100 rounded-full mx-auto mb-4 flex items-center justify-center">
                <svg class="w-8 h-8 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                </svg>
            </div>
            <h3 class="text-lg font-bold text-gray-800 mb-2" id="modalTitle">Berhasil!</h3>
            <p class="text-gray-600 mb-4" id="modalMessage">Absensi berhasil dicatat</p>
            <button onclick="closeModal()" class="bg-green-500 text-white px-6 py-2 rounded-lg font-semibold hover:bg-green-600 transition-all">
                OK
            </button>
        </div>
    </div>

    <!-- Leave Request Modal -->
    <div id="leaveRequestModal" class="hidden fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
        <div class="bg-white rounded-2xl p-6 max-w-md w-full">
            <div class="flex justify-between items-center mb-6">
                <h3 class="text-lg font-bold text-gray-800">Request Tanggal Libur</h3>
                <button onclick="closeLeaveRequestModal()" class="text-gray-500 hover:text-gray-700">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                    </svg>
                </button>
            </div>
            
            <form id="leaveRequestForm" class="space-y-4">
                <div>
                    <label for="leaveDate" class="block text-sm font-medium text-gray-700 mb-2">Tanggal Libur</label>
                    <input type="date" id="leaveDate" required class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                </div>
                
                <div>
                    <label for="leaveReason" class="block text-sm font-medium text-gray-700 mb-2">Alasan</label>
                    <textarea id="leaveReason" required rows="3" placeholder="Masukkan alasan request libur..." class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500"></textarea>
                </div>
                
                <div class="flex space-x-3">
                    <button type="submit" class="flex-1 bg-gradient-to-r from-indigo-500 to-purple-600 text-white py-3 rounded-lg font-semibold hover:from-indigo-600 hover:to-purple-700 transition-all">
                        Kirim Request
                    </button>
                    <button type="button" onclick="closeLeaveRequestModal()" class="flex-1 bg-gray-500 text-white py-3 rounded-lg font-semibold hover:bg-gray-600 transition-all">
                        Batal
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Profile Modal -->
    <div id="profileModal" class="hidden fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
        <div class="bg-white rounded-2xl p-6 max-w-md w-full">
            <div class="flex justify-between items-center mb-6">
                <h3 class="text-lg font-bold text-gray-800">Profil Karyawan</h3>
                <button onclick="closeProfileModal()" class="text-gray-500 hover:text-gray-700">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                    </svg>
                </button>
            </div>
            
            <form id="profileForm" class="space-y-4">
                <div class="text-center mb-6">
                    <div class="relative inline-block">
                        <img id="profileModalImage" src="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='gray'%3E%3Cpath d='M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z'/%3E%3C/svg%3E" 
                             class="w-24 h-24 rounded-full object-cover border-4 border-gray-200">
                        <input type="file" id="profilePictureInput" accept="image/*" class="hidden">
                        <button type="button" onclick="document.getElementById('profilePictureInput').click()" class="absolute -bottom-2 -right-2 w-8 h-8 bg-blue-500 text-white rounded-full flex items-center justify-center hover:bg-blue-600 transition-all">
                            <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 24 24">
                                <path d="M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04c.39-.39.39-1.02 0-1.41l-2.34-2.34c-.39-.39-1.02-.39-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/>
                            </svg>
                        </button>
                    </div>
                </div>

                <div>
                    <label for="profileName" class="block text-sm font-medium text-gray-700 mb-2">Nama Lengkap</label>
                    <input type="text" id="profileName" readonly class="w-full px-3 py-2 border border-gray-300 rounded-lg bg-gray-50 text-gray-600">
                </div>

                <div>
                    <label for="profileEmail" class="block text-sm font-medium text-gray-700 mb-2">Email</label>
                    <input type="email" id="profileEmail" readonly class="w-full px-3 py-2 border border-gray-300 rounded-lg bg-gray-50 text-gray-600">
                </div>

                <div>
                    <label for="currentPassword" class="block text-sm font-medium text-gray-700 mb-2">Password Lama</label>
                    <input type="password" id="currentPassword" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                </div>

                <div>
                    <label for="newPassword" class="block text-sm font-medium text-gray-700 mb-2">Password Baru</label>
                    <input type="password" id="newPassword" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                </div>

                <div>
                    <label for="confirmNewPassword" class="block text-sm font-medium text-gray-700 mb-2">Konfirmasi Password Baru</label>
                    <input type="password" id="confirmNewPassword" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                </div>
                
                <div class="flex space-x-3 pt-4">
                    <button type="submit" class="flex-1 bg-gradient-to-r from-blue-500 to-purple-600 text-white py-3 rounded-lg font-semibold hover:from-blue-600 hover:to-purple-700 transition-all">
                        Simpan Perubahan
                    </button>
                    <button type="button" onclick="closeProfileModal()" class="flex-1 bg-gray-500 text-white py-3 rounded-lg font-semibold hover:bg-gray-600 transition-all">
                        Batal
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Admin Profile Modal -->
    <div id="adminProfileModal" class="hidden fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
        <div class="bg-white rounded-2xl p-6 max-w-md w-full">
            <div class="flex justify-between items-center mb-6">
                <h3 class="text-lg font-bold text-gray-800">Profil Administrator</h3>
                <button onclick="closeAdminProfileModal()" class="text-gray-500 hover:text-gray-700">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                    </svg>
                </button>
            </div>
            
            <form id="adminProfileForm" class="space-y-4">
                <div class="text-center mb-6">
                    <div class="relative inline-block">
                        <img id="adminProfileModalImage" src="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='gray'%3E%3Cpath d='M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z'/%3E%3C/svg%3E" 
                             class="w-24 h-24 rounded-full object-cover border-4 border-gray-200">
                        <input type="file" id="adminProfilePictureInput" accept="image/*" class="hidden">
                        <button type="button" onclick="document.getElementById('adminProfilePictureInput').click()" class="absolute -bottom-2 -right-2 w-8 h-8 bg-blue-500 text-white rounded-full flex items-center justify-center hover:bg-blue-600 transition-all">
                            <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 24 24">
                                <path d="M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04c.39-.39.39-1.02 0-1.41l-2.34-2.34c-.39-.39-1.02-.39-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/>
                            </svg>
                        </button>
                    </div>
                </div>

                <div>
                    <label for="adminFullName" class="block text-sm font-medium text-gray-700 mb-2">Nama Lengkap</label>
                    <input type="text" id="adminFullName" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                </div>

                <div>
                    <label for="adminEmailField" class="block text-sm font-medium text-gray-700 mb-2">Email</label>
                    <input type="email" id="adminEmailField" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                </div>

                <div>
                    <label for="adminCurrentPassword" class="block text-sm font-medium text-gray-700 mb-2">Password Lama</label>
                    <input type="password" id="adminCurrentPassword" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                </div>

                <div>
                    <label for="adminNewPassword" class="block text-sm font-medium text-gray-700 mb-2">Password Baru</label>
                    <input type="password" id="adminNewPassword" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                </div>

                <div>
                    <label for="adminConfirmNewPassword" class="block text-sm font-medium text-gray-700 mb-2">Konfirmasi Password Baru</label>
                    <input type="password" id="adminConfirmNewPassword" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                </div>
                
                <div class="flex space-x-3 pt-4">
                    <button type="submit" class="flex-1 bg-gradient-to-r from-pink-500 to-red-500 text-white py-3 rounded-lg font-semibold hover:from-pink-600 hover:to-red-600 transition-all">
                        Simpan Perubahan
                    </button>
                    <button type="button" onclick="closeAdminProfileModal()" class="flex-1 bg-gray-500 text-white py-3 rounded-lg font-semibold hover:bg-gray-600 transition-all">
                        Batal
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Employee Schedule Modal -->
    <div id="employeeScheduleModal" class="hidden fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
        <div class="bg-white rounded-2xl p-6 max-w-7xl w-full max-h-[90vh] overflow-y-auto">
            <div class="flex justify-between items-center mb-6">
                <h3 class="text-lg font-bold text-gray-800">Jadwal Semua Karyawan (Format Excel)</h3>
                <button onclick="closeEmployeeScheduleModal()" class="text-gray-500 hover:text-gray-700">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                    </svg>
                </button>
            </div>
            
            <!-- Period Info -->
            <div class="mb-4 p-4 bg-blue-50 rounded-lg">
                <h5 class="font-semibold text-blue-800 mb-2">Periode Jadwal yang Ditampilkan</h5>
                <p class="text-sm text-blue-700" id="employeeScheduleRangeInfo">
                    <!-- Date range will be populated by JavaScript -->
                </p>
            </div>

            <!-- Excel-Style Schedule Table -->
            <div class="overflow-x-auto bg-white rounded-lg border">
                <table class="w-full text-sm" id="employeeScheduleTable">
                    <thead class="bg-gray-100">
                        <tr>
                            <th class="text-left py-3 px-4 font-semibold border-r sticky left-0 bg-gray-100 z-10">Nama Karyawan</th>
                            <th class="text-left py-3 px-4 font-semibold border-r sticky left-32 bg-gray-100 z-10">Jabatan</th>
                            <!-- Date columns will be generated by JavaScript -->
                        </tr>
                    </thead>
                    <tbody id="employeeScheduleExcelBody">
                        <!-- Employee rows will be generated by JavaScript -->
                    </tbody>
                </table>
            </div>
            
            <div class="mt-4 bg-yellow-50 p-4 rounded-lg">
                <h5 class="font-semibold text-yellow-800 mb-2">Keterangan Shift:</h5>
                <div class="grid grid-cols-2 md:grid-cols-4 gap-2 text-sm text-yellow-700">
                    <div><strong>S1:</strong> Shift 1 (07:30-15:00)</div>
                    <div><strong>S2:</strong> Shift 2 (14:30-21:30)</div>
                    <div><strong>FT:</strong> Full Time (08:00-21:30)</div>
                    <div><strong>L:</strong> Libur</div>
                </div>
            </div>
        </div>
    </div>

    <!-- Schedule Edit Modal -->
    <div id="scheduleEditModal" class="hidden fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
        <div class="bg-white rounded-2xl p-6 max-w-md w-full">
            <div class="flex justify-between items-center mb-6">
                <h3 class="text-lg font-bold text-gray-800">Edit Jadwal</h3>
                <button onclick="closeScheduleEditModal()" class="text-gray-500 hover:text-gray-700">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                    </svg>
                </button>
            </div>
            
            <form id="scheduleEditForm" class="space-y-4">
                <input type="hidden" id="editScheduleId">
                <div>
                    <label for="editScheduleType" class="block text-sm font-medium text-gray-700 mb-2">Jenis Shift</label>
                    <select id="editScheduleType" required class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500">
                        <option value="shift1">Shift 1 (07:30 - 15:00)</option>
                        <option value="shift2">Shift 2 (14:30 - 21:30)</option>
                        <option value="fulltime">Full Time (08:00 - 21:30)</option>
                        <option value="libur">Libur</option>
                    </select>
                </div>
                
                <div class="flex space-x-3">
                    <button type="submit" class="flex-1 bg-gradient-to-r from-blue-500 to-purple-600 text-white py-3 rounded-lg font-semibold hover:from-blue-600 hover:to-purple-700 transition-all">
                        Simpan Perubahan
                    </button>
                    <button type="button" onclick="closeScheduleEditModal()" class="flex-1 bg-gray-500 text-white py-3 rounded-lg font-semibold hover:bg-gray-600 transition-all">
                        Batal
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Google Authenticator Modal -->
    <div id="authenticatorModal" class="hidden fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
        <div class="bg-white rounded-2xl p-6 max-w-md w-full">
            <div class="flex justify-between items-center mb-6">
                <h3 class="text-lg font-bold text-gray-800">Verifikasi Absensi</h3>
                <button onclick="closeAuthenticatorModal()" class="text-gray-500 hover:text-gray-700">
                    <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                    </svg>
                </button>
            </div>
            
            <div class="text-center mb-6">
                <div class="w-16 h-16 bg-blue-100 rounded-full mx-auto mb-4 flex items-center justify-center">
                    <svg class="w-8 h-8 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"></path>
                    </svg>
                </div>
                <p class="text-gray-600 mb-4">Masukkan kode 6 digit dari Google Authenticator</p>
            </div>

            <form id="authenticatorForm" class="space-y-4">
                <div>
                    <label for="authCode" class="block text-sm font-medium text-gray-700 mb-2">Kode Authenticator</label>
                    <input type="text" id="authCode" maxlength="6" pattern="[0-9]{6}" required 
                           class="w-full px-4 py-3 text-center text-2xl font-mono border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all"
                           placeholder="000000">
                </div>
                
                <div class="flex space-x-3">
                    <button type="submit" class="flex-1 bg-gradient-to-r from-blue-500 to-purple-600 text-white py-3 rounded-lg font-semibold hover:from-blue-600 hover:to-purple-700 transition-all">
                        Verifikasi
                    </button>
                    <button type="button" onclick="closeAuthenticatorModal()" class="flex-1 bg-gray-500 text-white py-3 rounded-lg font-semibold hover:bg-gray-600 transition-all">
                        Batal
                    </button>
                </div>
            </form>

            <div class="mt-6 p-4 bg-blue-50 rounded-lg">
                <div class="flex items-start space-x-3">
                    <svg class="w-5 h-5 text-blue-600 mt-0.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                    </svg>
                    <div>
                        <p class="text-sm font-medium text-blue-800">Cara menggunakan:</p>
                        <p class="text-xs text-blue-700 mt-1">Buka aplikasi Google Authenticator di ponsel Anda dan masukkan kode 6 digit yang ditampilkan untuk akun "Sistem Absensi"</p>
                    </div>
                </div>
            </div>

            <!-- Settings Section -->
            <div id="settingsSection" class="hidden bg-white rounded-2xl p-6 shadow-lg">
                <h3 class="text-lg font-bold text-gray-800 mb-6">Pengaturan Sistem</h3>
                
                <!-- Logo Settings -->
                <div class="mb-8 p-6 bg-gray-50 rounded-lg">
                    <h4 class="text-md font-bold text-gray-800 mb-4">Logo Website</h4>
                    <div class="flex items-center space-x-4 mb-4">
                        <div class="w-20 h-20 bg-gradient-to-r from-blue-500 to-purple-600 rounded-full flex items-center justify-center">
                            <svg id="currentLogo" class="w-10 h-10 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"></path>
                            </svg>
                        </div>
                        <div>
                            <p class="text-sm text-gray-600 mb-2">Logo saat ini</p>
                            <input type="file" id="logoUpload" accept="image/*" class="hidden">
                            <button onclick="document.getElementById('logoUpload').click()" class="bg-blue-500 text-white px-4 py-2 rounded-lg text-sm hover:bg-blue-600 transition-all">
                                Ubah Logo
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Background Settings -->
                <div class="mb-8 p-6 bg-gray-50 rounded-lg">
                    <h4 class="text-md font-bold text-gray-800 mb-4">Background Website</h4>
                    <div class="grid grid-cols-2 md:grid-cols-4 gap-3 mb-4">
                        <button onclick="changeBackground('gradient-blue')" class="h-16 bg-gradient-to-br from-blue-50 to-indigo-100 rounded-lg border-2 border-transparent hover:border-blue-500 transition-all">
                            <span class="text-xs text-gray-600">Blue</span>
                        </button>
                        <button onclick="changeBackground('gradient-green')" class="h-16 bg-gradient-to-br from-green-50 to-emerald-100 rounded-lg border-2 border-transparent hover:border-green-500 transition-all">
                            <span class="text-xs text-gray-600">Green</span>
                        </button>
                        <button onclick="changeBackground('gradient-purple')" class="h-16 bg-gradient-to-br from-purple-50 to-pink-100 rounded-lg border-2 border-transparent hover:border-purple-500 transition-all">
                            <span class="text-xs text-gray-600">Purple</span>
                        </button>
                        <button onclick="changeBackground('gradient-orange')" class="h-16 bg-gradient-to-br from-orange-50 to-red-100 rounded-lg border-2 border-transparent hover:border-orange-500 transition-all">
                            <span class="text-xs text-gray-600">Orange</span>
                        </button>
                    </div>
                    <div class="flex space-x-3">
                        <input type="color" id="bgColorPicker" class="w-12 h-10 rounded border">
                        <button onclick="applyCustomBackground()" class="bg-purple-500 text-white px-4 py-2 rounded-lg text-sm hover:bg-purple-600 transition-all">
                            Terapkan Warna Custom
                        </button>
                    </div>
                </div>

                <!-- Export Data -->
                <div class="p-6 bg-gray-50 rounded-lg">
                    <h4 class="text-md font-bold text-gray-800 mb-4">Export Data</h4>
                    <div class="flex flex-wrap gap-3">
                        <button onclick="exportToExcel()" class="bg-green-500 text-white px-6 py-3 rounded-lg font-semibold hover:bg-green-600 transition-all flex items-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                            </svg>
                            <span>Export Excel</span>
                        </button>
                        <button onclick="exportToPDF()" class="bg-red-500 text-white px-6 py-3 rounded-lg font-semibold hover:bg-red-600 transition-all flex items-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path>
                            </svg>
                            <span>Export PDF</span>
                        </button>
                        <button onclick="exportAllData()" class="bg-blue-500 text-white px-6 py-3 rounded-lg font-semibold hover:bg-blue-600 transition-all flex items-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16v1a3 3 0 003 3h10a3 3 0 003-3v-1m-4-4l-4 4m0 0l-4-4m4 4V4"></path>
                            </svg>
                            <span>Export Semua Data</span>
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Data storage
        let currentUser = null;
        let attendanceData = JSON.parse(localStorage.getItem('attendanceData')) || [];
        let scheduleData = JSON.parse(localStorage.getItem('scheduleData')) || [];
        let bulkScheduleData = JSON.parse(localStorage.getItem('bulkScheduleData')) || [];
        let leaveRequestsData = JSON.parse(localStorage.getItem('leaveRequestsData')) || [];
        let employeeData = JSON.parse(localStorage.getItem('employeeData')) || [
            {
                id: 1,
                fullName: 'Andi Pratama',
                email: 'andi@gmail.com',
                phone: '081234567890',
                position: 'Staff IT',
                address: 'Jl. Merdeka No. 123, Jakarta',
                password: '12345',
                createdAt: new Date().toLocaleDateString('id-ID')
            }
        ];
        let adminData = JSON.parse(localStorage.getItem('adminData')) || {
            fullName: 'Administrator',
            email: 'admin@gmail.com',
            password: 'admin'
        };
        let html5QrcodeScanner = null;
        let currentScanType = null;
        let currentEditingSchedule = null;

        // Shift schedules configuration
        const shiftSchedules = {
            shift1: {
                name: 'Shift 1',
                startTime: '07:30',
                endTime: '15:00',
                breaks: [
                    { name: 'Istirahat Pertama', time: '12:00-14:30', duration: '1 jam', activeStart: '12:00', activeEnd: '14:30' },
                    { name: 'Istirahat Kedua', time: '12:00-14:30', duration: '1 jam', activeStart: '12:00', activeEnd: '14:30' }
                ]
            },
            shift2: {
                name: 'Shift 2', 
                startTime: '14:30',
                endTime: '21:30',
                breaks: [
                    { name: 'Istirahat Pertama', time: '18:00-20:00', duration: '45 menit', activeStart: '18:00', activeEnd: '20:00' },
                    { name: 'Istirahat Kedua', time: '18:00-20:00', duration: '45 menit', activeStart: '18:00', activeEnd: '20:00' }
                ]
            },
            fulltime: {
                name: 'Full Time',
                startTime: '08:00', 
                endTime: '21:30',
                breaks: [
                    { name: 'Istirahat Siang Pertama', time: '12:00-14:30', duration: '1 jam', activeStart: '12:00', activeEnd: '14:30' },
                    { name: 'Istirahat Siang Kedua', time: '12:00-14:30', duration: '1 jam', activeStart: '12:00', activeEnd: '14:30' },
                    { name: 'Istirahat Sore', time: '15:30-17:30', duration: '45 menit', activeStart: '15:30', activeEnd: '17:30' },
                    { name: 'Istirahat Malam Pertama', time: '18:00-20:00', duration: '45 menit', activeStart: '18:00', activeEnd: '20:00' },
                    { name: 'Istirahat Malam Kedua', time: '18:00-20:00', duration: '45 menit', activeStart: '18:00', activeEnd: '20:00' }
                ]
            },
            libur: {
                name: 'Libur',
                startTime: '-',
                endTime: '-',
                breaks: []
            }
        };

        // Initialize
        document.addEventListener('DOMContentLoaded', function() {
            updateCurrentDate();
            setInterval(updateCurrentDate, 60000); // Update every minute
            generateQRCode();
            updateCurrentScheduleDisplay();
            updateBreakButtons();
            updateFinishWorkButton();
            loadUserProfile();
            loadTodaySchedule();
            populateYearOptions();
            // Update break buttons every minute to check active time
            setInterval(updateBreakButtons, 60000);
            setInterval(updateFinishWorkButton, 60000);
            setInterval(updateCurrentScheduleDisplay, 60000);
            // Check for auto finish work every minute
            setInterval(checkAutoFinishWork, 60000);
        });

        function updateCurrentDate() {
            const now = new Date();
            const options = { 
                weekday: 'long', 
                year: 'numeric', 
                month: 'long', 
                day: 'numeric' 
            };
            document.getElementById('currentDate').textContent = now.toLocaleDateString('id-ID', options);
        }

        // Update current schedule display for employee
        function updateCurrentScheduleDisplay() {
            if (!currentUser || currentUser.role !== 'employee') return;
            
            const today = new Date().toISOString().split('T')[0];
            const todaySchedule = bulkScheduleData.find(schedule => 
                schedule.employee === currentUser.name && schedule.date === today
            );
            
            const scheduleDisplay = document.getElementById('currentScheduleDisplay');
            if (!scheduleDisplay) return;
            
            if (!todaySchedule) {
                scheduleDisplay.innerHTML = '<p class="text-gray-500">Belum ada jadwal untuk hari ini</p>';
                return;
            }
            
            const schedule = shiftSchedules[todaySchedule.shiftType];
            if (!schedule) return;
            
            let html = '';
            
            if (todaySchedule.shiftType === 'libur') {
                html = `
                    <div class="flex justify-between items-center p-4 bg-gray-100 rounded-lg">
                        <span class="font-medium text-gray-700">Status</span>
                        <span class="text-gray-600 font-semibold">Hari Libur</span>
                    </div>
                `;
            } else {
                html = `
                    <div class="flex justify-between items-center p-3 bg-blue-50 rounded-lg">
                        <span class="font-medium text-gray-700">Jam Masuk</span>
                        <span class="text-blue-600 font-semibold">${schedule.startTime}</span>
                    </div>
                    <div class="flex justify-between items-center p-3 bg-green-50 rounded-lg">
                        <span class="font-medium text-gray-700">Jam Pulang</span>
                        <span class="text-green-600 font-semibold">${schedule.endTime}</span>
                    </div>
                `;
                
                schedule.breaks.forEach((breakTime, index) => {
                    const colors = ['yellow', 'orange', 'purple'];
                    const color = colors[index] || 'yellow';
                    html += `
                        <div class="flex justify-between items-center p-3 bg-${color}-50 rounded-lg">
                            <span class="font-medium text-gray-700">${breakTime.name}</span>
                            <span class="text-${color}-600 font-semibold">${breakTime.time}</span>
                        </div>
                    `;
                });
            }
            
            scheduleDisplay.innerHTML = html;
        }

        // Check if current time is within break active hours
        function isBreakTimeActive(breakTime) {
            const now = new Date();
            const currentTime = now.getHours() * 100 + now.getMinutes(); // Convert to HHMM format
            
            const startTime = parseInt(breakTime.activeStart.replace(':', ''));
            const endTime = parseInt(breakTime.activeEnd.replace(':', ''));
            
            return currentTime >= startTime && currentTime <= endTime;
        }

        // Update break buttons based on current employee schedule
        function updateBreakButtons() {
            const breakButtons = document.getElementById('breakButtons');
            if (!breakButtons || !currentUser || currentUser.role !== 'employee') return;
            
            const today = new Date().toISOString().split('T')[0];
            const todaySchedule = bulkScheduleData.find(schedule => 
                schedule.employee === currentUser.name && schedule.date === today
            );
            
            if (!todaySchedule) {
                breakButtons.innerHTML = '';
                return;
            }
            
            const schedule = shiftSchedules[todaySchedule.shiftType];
            
            if (!schedule || todaySchedule.shiftType === 'libur') {
                breakButtons.innerHTML = '';
                return;
            }
            
            let html = '';
            
            schedule.breaks.forEach((breakTime, index) => {
                const colors = [
                    'from-yellow-400 to-orange-500 hover:from-yellow-500 hover:to-orange-600',
                    'from-orange-400 to-red-500 hover:from-orange-500 hover:to-red-600', 
                    'from-purple-400 to-pink-500 hover:from-purple-500 hover:to-pink-600',
                    'from-teal-400 to-blue-500 hover:from-teal-500 hover:to-blue-600',
                    'from-pink-400 to-rose-500 hover:from-pink-500 hover:to-rose-600'
                ];
                const color = colors[index] || colors[0];
                
                const isActive = isBreakTimeActive(breakTime);
                const buttonClass = isActive 
                    ? `bg-gradient-to-r ${color} text-white` 
                    : 'bg-gray-300 text-gray-500 cursor-not-allowed';
                
                const onClickAction = isActive 
                    ? `onclick="showAuthenticatorModal('${breakTime.name.toLowerCase().replace(/\s+/g, '_')}')"` 
                    : 'onclick="showInactiveBreakMessage()"';
                
                html += `
                    <button ${onClickAction} 
                            class="${buttonClass} p-4 rounded-2xl flex items-center justify-center space-x-3 transition-all ${isActive ? 'transform hover:scale-105' : ''}">
                        <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                        </svg>
                        <span class="font-semibold">${breakTime.name}</span>
                        <span class="text-sm opacity-90">(${breakTime.duration})</span>
                    </button>
                `;
            });
            
            breakButtons.innerHTML = html;
        }

        function showInactiveBreakMessage() {
            showSuccessModal('Waktu Istirahat Belum Aktif!', 'Tombol istirahat hanya aktif pada jam yang telah ditentukan');
        }

        // Check if current time is within finish work active hours
        function isFinishWorkTimeActive() {
            if (!currentUser || currentUser.role !== 'employee') return false;
            
            const today = new Date().toISOString().split('T')[0];
            const todaySchedule = bulkScheduleData.find(schedule => 
                schedule.employee === currentUser.name && schedule.date === today
            );
            
            if (!todaySchedule) return false;
            
            const now = new Date();
            const currentTime = now.getHours() * 100 + now.getMinutes(); // Convert to HHMM format
            
            let activeStart, activeEnd;
            
            switch(todaySchedule.shiftType) {
                case 'shift1':
                    activeStart = 1450; // 14:50
                    activeEnd = 1520;   // 15:20
                    break;
                case 'shift2':
                case 'fulltime':
                    activeStart = 2120; // 21:20
                    activeEnd = 2150;   // 21:50
                    break;
                default:
                    return false;
            }
            
            return currentTime >= activeStart && currentTime <= activeEnd;
        }

        // Update finish work button based on time
        function updateFinishWorkButton() {
            const finishButton = document.getElementById('finishWorkButton');
            if (!finishButton) return;
            
            const isActive = isFinishWorkTimeActive();
            
            if (isActive) {
                finishButton.className = 'bg-gradient-to-r from-green-400 to-blue-500 text-white p-6 rounded-2xl flex items-center justify-center space-x-3 hover:from-green-500 hover:to-blue-600 transition-all transform hover:scale-105';
                finishButton.onclick = () => handleFinishWork();
            } else {
                finishButton.className = 'bg-gray-300 text-gray-500 cursor-not-allowed p-6 rounded-2xl flex items-center justify-center space-x-3';
                finishButton.onclick = () => showInactiveFinishMessage();
            }
        }

        function showInactiveFinishMessage() {
            if (!currentUser || currentUser.role !== 'employee') return;
            
            const today = new Date().toISOString().split('T')[0];
            const todaySchedule = bulkScheduleData.find(schedule => 
                schedule.employee === currentUser.name && schedule.date === today
            );
            
            let timeRange = '';
            
            if (todaySchedule) {
                switch(todaySchedule.shiftType) {
                    case 'shift1':
                        timeRange = '14:50-15:20';
                        break;
                    case 'shift2':
                    case 'fulltime':
                        timeRange = '21:20-21:50';
                        break;
                    default:
                        timeRange = 'waktu yang ditentukan';
                }
            } else {
                timeRange = 'waktu yang ditentukan';
            }
            
            showSuccessModal('Tombol Belum Aktif!', `Tombol selesai kerja aktif pada jam ${timeRange}`);
        }

        function handleFinishWork() {
            if (isFinishWorkTimeActive()) {
                showAuthenticatorModal('selesai');
            } else {
                showInactiveFinishMessage();
            }
        }

        // Auto finish work when time passes the active window
        function checkAutoFinishWork() {
            if (!currentUser || currentUser.role !== 'employee') return;
            
            const today = new Date().toISOString().split('T')[0];
            const todaySchedule = bulkScheduleData.find(schedule => 
                schedule.employee === currentUser.name && schedule.date === today
            );
            
            if (!todaySchedule) return;
            
            const now = new Date();
            const currentTime = now.getHours() * 100 + now.getMinutes();
            
            let autoFinishTime;
            
            switch(todaySchedule.shiftType) {
                case 'shift1':
                    autoFinishTime = 1520; // 15:20
                    break;
                case 'shift2':
                case 'fulltime':
                    autoFinishTime = 2150; // 21:50
                    break;
                default:
                    return;
            }
            
            // Check if we just passed the auto finish time (within 1 minute window)
            if (currentTime === autoFinishTime || currentTime === autoFinishTime + 1) {
                // Check if user hasn't already finished work today
                const todayDate = new Date().toLocaleDateString('id-ID');
                const hasFinishedToday = attendanceData.some(record => 
                    record.email === currentUser.email && 
                    record.date === todayDate && 
                    record.type === 'selesai'
                );
                
                if (!hasFinishedToday) {
                    // Auto finish work
                    scanAttendance('selesai');
                    showSuccessModal('Auto Selesai Kerja!', 'Sistem otomatis mencatat selesai kerja karena melewati batas waktu');
                }
            }
        }

        // Leave Request Functions
        function showLeaveRequestModal() {
            document.getElementById('leaveRequestModal').classList.remove('hidden');
            // Set minimum date to today
            const today = new Date().toISOString().split('T')[0];
            document.getElementById('leaveDate').setAttribute('min', today);
        }

        function closeLeaveRequestModal() {
            document.getElementById('leaveRequestModal').classList.add('hidden');
            document.getElementById('leaveRequestForm').reset();
        }

        // Handle leave request form submission
        document.getElementById('leaveRequestForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const leaveDate = document.getElementById('leaveDate').value;
            const leaveReason = document.getElementById('leaveReason').value.trim();
            
            const leaveRequest = {
                id: Date.now(),
                employee: currentUser.name,
                email: currentUser.email,
                date: leaveDate,
                reason: leaveReason,
                status: 'Pending',
                requestDate: new Date().toLocaleDateString('id-ID'),
                requestTime: new Date().toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' })
            };
            
            leaveRequestsData.push(leaveRequest);
            localStorage.setItem('leaveRequestsData', JSON.stringify(leaveRequestsData));
            
            closeLeaveRequestModal();
            showSuccessModal('Request Berhasil!', `Request libur tanggal ${new Date(leaveDate).toLocaleDateString('id-ID')} telah dikirim ke admin`);
        });

        // Login functionality
        document.getElementById('loginForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const email = document.getElementById('email').value.trim();
            const password = document.getElementById('password').value.trim();
            
            if (email === adminData.email && password === adminData.password) {
                currentUser = { email: adminData.email, role: 'admin', name: adminData.fullName };
                document.getElementById('adminName').textContent = adminData.fullName;
                document.getElementById('adminEmail').textContent = adminData.email;
                loadAdminProfile();
                showPage('adminPage');
                loadAttendanceData();
                loadScheduleData();
                loadEmployeeData();
                showSuccessModal('Login Berhasil!', `Selamat datang ${adminData.fullName}`);
            } else {
                // Check if employee exists in database
                const employee = employeeData.find(emp => emp.email === email && emp.password === password);
                if (employee) {
                    currentUser = { 
                        email: employee.email, 
                        role: 'employee', 
                        name: employee.fullName,
                        position: employee.position 
                    };
                    document.getElementById('userName').textContent = currentUser.name;
                    document.getElementById('userEmail').textContent = currentUser.email;
                    showPage('employeePage');
                    showSuccessModal('Login Berhasil!', `Selamat datang ${currentUser.name}`);
                } else if (email && password) {
                    showSuccessModal('Login Gagal!', 'Email atau password salah');
                } else {
                    showSuccessModal('Login Gagal!', 'Email dan password harus diisi');
                }
            }
        });

        function showPage(pageId) {
            document.getElementById('loginPage').classList.add('hidden');
            document.getElementById('employeePage').classList.add('hidden');
            document.getElementById('adminPage').classList.add('hidden');
            document.getElementById(pageId).classList.remove('hidden');
        }

        function logout() {
            currentUser = null;
            document.getElementById('email').value = '';
            document.getElementById('password').value = '';
            showPage('loginPage');
        }

        // Attendance functionality
        // Google Authenticator Functions
        let currentAttendanceType = null;

        // Generate TOTP secret for demo purposes
        const TOTP_SECRET = 'JBSWY3DPEHPK3PXP'; // Base32 encoded secret
        
        function showAuthenticatorModal(type) {
            currentAttendanceType = type;
            document.getElementById('authenticatorModal').classList.remove('hidden');
            document.getElementById('authCode').value = '';
            document.getElementById('authCode').focus();
        }

        function closeAuthenticatorModal() {
            document.getElementById('authenticatorModal').classList.add('hidden');
            currentAttendanceType = null;
        }

        // Simple TOTP implementation for demo
        function generateTOTP(secret, timeStep = 30) {
            const now = Math.floor(Date.now() / 1000);
            const counter = Math.floor(now / timeStep);
            
            // For demo purposes, generate a predictable 6-digit code
            // In real implementation, use proper TOTP algorithm
            const demoCode = String((counter % 900000) + 100000);
            return demoCode;
        }

        function verifyTOTP(inputCode) {
            // For demo purposes, accept these codes:
            const validCodes = ['123456', '654321', '111111', '222222', '333333'];
            
            // Also generate current TOTP for demo
            const currentTOTP = generateTOTP(TOTP_SECRET);
            validCodes.push(currentTOTP);
            
            return validCodes.includes(inputCode);
        }

        // Handle authenticator form submission
        document.getElementById('authenticatorForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const authCode = document.getElementById('authCode').value.trim();
            
            if (authCode.length !== 6) {
                showSuccessModal('Kode Tidak Valid!', 'Kode harus terdiri dari 6 digit');
                return;
            }
            
            if (verifyTOTP(authCode)) {
                closeAuthenticatorModal();
                scanAttendance(currentAttendanceType);
            } else {
                showSuccessModal('Verifikasi Gagal!', 'Kode authenticator tidak valid. Silakan coba lagi.');
                document.getElementById('authCode').value = '';
                document.getElementById('authCode').focus();
            }
        });

        // Auto-format input to numbers only
        document.getElementById('authCode').addEventListener('input', function(e) {
            e.target.value = e.target.value.replace(/[^0-9]/g, '');
        });

        function scanAttendance(type) {
            const now = new Date();
            const timeString = now.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });
            const dateString = now.toLocaleDateString('id-ID');
            
            const attendance = {
                employee: currentUser.name,
                email: currentUser.email,
                date: dateString,
                type: type,
                time: timeString,
                timestamp: now.getTime()
            };
            
            attendanceData.push(attendance);
            localStorage.setItem('attendanceData', JSON.stringify(attendanceData));
            
            let message = '';
            switch(type) {
                case 'masuk':
                    message = `Absen masuk berhasil dicatat pada ${timeString}`;
                    break;
                case 'istirahat':
                    message = `Waktu istirahat berhasil dicatat pada ${timeString}`;
                    break;
                case 'selesai':
                    message = `Selesai kerja berhasil dicatat pada ${timeString}`;
                    break;
            }
            
            showSuccessModal('Absensi Berhasil!', message);
        }

        function showSuccessModal(title, message) {
            document.getElementById('modalTitle').textContent = title;
            document.getElementById('modalMessage').textContent = message;
            document.getElementById('successModal').classList.remove('hidden');
        }

        function closeModal() {
            document.getElementById('successModal').classList.add('hidden');
        }

        // Profile Functions
        function loadUserProfile() {
            if (currentUser && currentUser.role === 'employee') {
                const employee = employeeData.find(emp => emp.email === currentUser.email);
                if (employee) {
                    // Load saved profile picture
                    const savedImage = localStorage.getItem(`profileImage_${currentUser.email}`);
                    if (savedImage) {
                        document.getElementById('profileImage').src = savedImage;
                    }
                }
            }
        }

        function loadAdminProfile() {
            // Load saved admin profile picture
            const savedImage = localStorage.getItem('adminProfileImage');
            if (savedImage) {
                document.getElementById('adminProfileImage').src = savedImage;
            }
        }

        function showAdminProfileModal() {
            document.getElementById('adminFullName').value = adminData.fullName;
            document.getElementById('adminEmailField').value = adminData.email;
            
            // Load current profile picture
            const savedImage = localStorage.getItem('adminProfileImage');
            if (savedImage) {
                document.getElementById('adminProfileModalImage').src = savedImage;
            }
            
            document.getElementById('adminProfileModal').classList.remove('hidden');
        }

        function closeAdminProfileModal() {
            document.getElementById('adminProfileModal').classList.add('hidden');
            document.getElementById('adminProfileForm').reset();
        }

        function showProfileModal() {
            if (currentUser && currentUser.role === 'employee') {
                const employee = employeeData.find(emp => emp.email === currentUser.email);
                if (employee) {
                    document.getElementById('profileName').value = employee.fullName;
                    document.getElementById('profileEmail').value = employee.email;
                    
                    // Load current profile picture
                    const savedImage = localStorage.getItem(`profileImage_${currentUser.email}`);
                    if (savedImage) {
                        document.getElementById('profileModalImage').src = savedImage;
                    }
                    
                    document.getElementById('profileModal').classList.remove('hidden');
                }
            }
        }

        function closeProfileModal() {
            document.getElementById('profileModal').classList.add('hidden');
            document.getElementById('profileForm').reset();
        }

        function changeProfilePicture() {
            document.getElementById('profilePictureInput').click();
        }

        // Handle profile picture change
        document.getElementById('profilePictureInput').addEventListener('change', function(e) {
            const file = e.target.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    const imageData = e.target.result;
                    document.getElementById('profileModalImage').src = imageData;
                };
                reader.readAsDataURL(file);
            }
        });

        // Handle admin profile picture change
        document.getElementById('adminProfilePictureInput').addEventListener('change', function(e) {
            const file = e.target.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    const imageData = e.target.result;
                    document.getElementById('adminProfileModalImage').src = imageData;
                };
                reader.readAsDataURL(file);
            }
        });

        // Handle profile form submission
        document.getElementById('profileForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const currentPassword = document.getElementById('currentPassword').value.trim();
            const newPassword = document.getElementById('newPassword').value.trim();
            const confirmNewPassword = document.getElementById('confirmNewPassword').value.trim();
            
            if (currentPassword || newPassword || confirmNewPassword) {
                // Validate password change
                const employee = employeeData.find(emp => emp.email === currentUser.email);
                if (!employee) {
                    showSuccessModal('Error!', 'Data karyawan tidak ditemukan');
                    return;
                }
                
                if (currentPassword !== employee.password) {
                    showSuccessModal('Error!', 'Password lama tidak benar');
                    return;
                }
                
                if (newPassword !== confirmNewPassword) {
                    showSuccessModal('Error!', 'Password baru dan konfirmasi tidak sama');
                    return;
                }
                
                if (newPassword.length < 5) {
                    showSuccessModal('Error!', 'Password baru minimal 5 karakter');
                    return;
                }
                
                // Update password
                employee.password = newPassword;
                localStorage.setItem('employeeData', JSON.stringify(employeeData));
            }
            
            // Save profile picture
            const profileImage = document.getElementById('profileModalImage').src;
            if (profileImage && !profileImage.includes('data:image/svg+xml')) {
                localStorage.setItem(`profileImage_${currentUser.email}`, profileImage);
                document.getElementById('profileImage').src = profileImage;
            }
            
            closeProfileModal();
            showSuccessModal('Berhasil!', 'Profil berhasil diperbarui');
        });

        // Handle admin profile form submission
        document.getElementById('adminProfileForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const fullName = document.getElementById('adminFullName').value.trim();
            const email = document.getElementById('adminEmailField').value.trim();
            const currentPassword = document.getElementById('adminCurrentPassword').value.trim();
            const newPassword = document.getElementById('adminNewPassword').value.trim();
            const confirmNewPassword = document.getElementById('adminConfirmNewPassword').value.trim();
            
            // Update basic info
            if (fullName) {
                adminData.fullName = fullName;
                document.getElementById('adminName').textContent = fullName;
                if (currentUser) currentUser.name = fullName;
            }
            
            if (email) {
                adminData.email = email;
                document.getElementById('adminEmail').textContent = email;
                if (currentUser) currentUser.email = email;
            }
            
            // Validate and update password if provided
            if (currentPassword || newPassword || confirmNewPassword) {
                if (currentPassword !== adminData.password) {
                    showSuccessModal('Error!', 'Password lama tidak benar');
                    return;
                }
                
                if (newPassword !== confirmNewPassword) {
                    showSuccessModal('Error!', 'Password baru dan konfirmasi tidak sama');
                    return;
                }
                
                if (newPassword.length < 5) {
                    showSuccessModal('Error!', 'Password baru minimal 5 karakter');
                    return;
                }
                
                adminData.password = newPassword;
            }
            
            // Save profile picture
            const profileImage = document.getElementById('adminProfileModalImage').src;
            if (profileImage && !profileImage.includes('data:image/svg+xml')) {
                localStorage.setItem('adminProfileImage', profileImage);
                document.getElementById('adminProfileImage').src = profileImage;
            }
            
            // Save admin data
            localStorage.setItem('adminData', JSON.stringify(adminData));
            
            closeAdminProfileModal();
            showSuccessModal('Berhasil!', 'Profil admin berhasil diperbarui');
        });

        // Admin functionality
        function showAdminSection(section) {
            document.getElementById('attendanceSection').classList.add('hidden');
            document.getElementById('scheduleSection').classList.add('hidden');
            document.getElementById('employeesSection').classList.add('hidden');
            document.getElementById('leavesSection').classList.add('hidden');
            document.getElementById('barcodeSection').classList.add('hidden');
            document.getElementById('settingsSection').classList.add('hidden');
            document.getElementById('attendanceTab').classList.remove('bg-blue-500', 'text-white');
            document.getElementById('attendanceTab').classList.add('text-gray-600');
            document.getElementById('scheduleTab').classList.remove('bg-blue-500', 'text-white');
            document.getElementById('scheduleTab').classList.add('text-gray-600');
            document.getElementById('employeesTab').classList.remove('bg-blue-500', 'text-white');
            document.getElementById('employeesTab').classList.add('text-gray-600');
            document.getElementById('leavesTab').classList.remove('bg-blue-500', 'text-white');
            document.getElementById('leavesTab').classList.add('text-gray-600');
            document.getElementById('barcodeTab').classList.remove('bg-blue-500', 'text-white');
            document.getElementById('barcodeTab').classList.add('text-gray-600');
            document.getElementById('settingsTab').classList.remove('bg-blue-500', 'text-white');
            document.getElementById('settingsTab').classList.add('text-gray-600');
            
            if (section === 'attendance') {
                document.getElementById('attendanceSection').classList.remove('hidden');
                document.getElementById('attendanceTab').classList.add('bg-blue-500', 'text-white');
                document.getElementById('attendanceTab').classList.remove('text-gray-600');
                loadAttendanceData();
            } else if (section === 'schedule') {
                document.getElementById('scheduleSection').classList.remove('hidden');
                document.getElementById('scheduleTab').classList.add('bg-blue-500', 'text-white');
                document.getElementById('scheduleTab').classList.remove('text-gray-600');
                loadScheduleData();
            } else if (section === 'employees') {
                document.getElementById('employeesSection').classList.remove('hidden');
                document.getElementById('employeesTab').classList.add('bg-blue-500', 'text-white');
                document.getElementById('employeesTab').classList.remove('text-gray-600');
                loadEmployeeData();
            } else if (section === 'leaves') {
                document.getElementById('leavesSection').classList.remove('hidden');
                document.getElementById('leavesTab').classList.add('bg-blue-500', 'text-white');
                document.getElementById('leavesTab').classList.remove('text-gray-600');
                loadLeaveRequestsData();
            } else if (section === 'barcode') {
                document.getElementById('barcodeSection').classList.remove('hidden');
                document.getElementById('barcodeTab').classList.add('bg-blue-500', 'text-white');
                document.getElementById('barcodeTab').classList.remove('text-gray-600');
                generateQRCode();
            } else if (section === 'settings') {
                document.getElementById('settingsSection').classList.remove('hidden');
                document.getElementById('settingsTab').classList.add('bg-blue-500', 'text-white');
                document.getElementById('settingsTab').classList.remove('text-gray-600');
            }
        }

        // Admin Settings Functions
        function showAdminSettings() {
            showAdminSection('settings');
        }

        // Logo upload handler
        document.getElementById('logoUpload').addEventListener('change', function(e) {
            const file = e.target.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    const logoData = e.target.result;
                    // Update logo in login page
                    const loginLogo = document.querySelector('#loginPage .w-20.h-20');
                    if (loginLogo) {
                        loginLogo.innerHTML = `<img src="${logoData}" class="w-full h-full rounded-full object-cover">`;
                    }
                    // Save logo to localStorage
                    localStorage.setItem('customLogo', logoData);
                    showSuccessModal('Berhasil!', 'Logo berhasil diperbarui');
                };
                reader.readAsDataURL(file);
            }
        });

        function changeBackground(type) {
            const body = document.body;
            
            switch(type) {
                case 'gradient-blue':
                    body.className = 'bg-gradient-to-br from-blue-50 to-indigo-100 min-h-screen';
                    break;
                case 'gradient-green':
                    body.className = 'bg-gradient-to-br from-green-50 to-emerald-100 min-h-screen';
                    break;
                case 'gradient-purple':
                    body.className = 'bg-gradient-to-br from-purple-50 to-pink-100 min-h-screen';
                    break;
                case 'gradient-orange':
                    body.className = 'bg-gradient-to-br from-orange-50 to-red-100 min-h-screen';
                    break;
            }
            
            localStorage.setItem('customBackground', type);
            showSuccessModal('Berhasil!', 'Background berhasil diubah');
        }

        function applyCustomBackground() {
            const color = document.getElementById('bgColorPicker').value;
            const body = document.body;
            body.style.background = `linear-gradient(135deg, ${color}20, ${color}40)`;
            localStorage.setItem('customBackgroundColor', color);
            showSuccessModal('Berhasil!', 'Background custom berhasil diterapkan');
        }

        // Export Functions
        function exportToExcel() {
            // Create CSV content
            let csvContent = "data:text/csv;charset=utf-8,";
            csvContent += "Karyawan,Email,Tanggal,Jenis,Waktu\n";
            
            attendanceData.forEach(record => {
                csvContent += `${record.employee},${record.email},${record.date},${record.type},${record.time}\n`;
            });
            
            // Create download link
            const encodedUri = encodeURI(csvContent);
            const link = document.createElement("a");
            link.setAttribute("href", encodedUri);
            link.setAttribute("download", `data_absensi_${new Date().toISOString().split('T')[0]}.csv`);
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
            
            showSuccessModal('Berhasil!', 'Data absensi berhasil diexport ke Excel');
        }

        function exportToPDF() {
            // Create a simple HTML table for printing
            const printWindow = window.open('', '_blank');
            let htmlContent = `
                <html>
                <head>
                    <title>Data Absensi Karyawan</title>
                    <style>
                        body { font-family: Arial, sans-serif; margin: 20px; }
                        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
                        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
                        th { background-color: #f2f2f2; }
                        h1 { color: #333; text-align: center; }
                        .header { text-align: center; margin-bottom: 30px; }
                    </style>
                </head>
                <body>
                    <div class="header">
                        <h1>LAPORAN DATA ABSENSI KARYAWAN</h1>
                        <p>Tanggal Export: ${new Date().toLocaleDateString('id-ID')}</p>
                    </div>
                    <table>
                        <thead>
                            <tr>
                                <th>No</th>
                                <th>Karyawan</th>
                                <th>Email</th>
                                <th>Tanggal</th>
                                <th>Jenis</th>
                                <th>Waktu</th>
                            </tr>
                        </thead>
                        <tbody>
            `;
            
            attendanceData.forEach((record, index) => {
                htmlContent += `
                    <tr>
                        <td>${index + 1}</td>
                        <td>${record.employee}</td>
                        <td>${record.email}</td>
                        <td>${record.date}</td>
                        <td>${record.type}</td>
                        <td>${record.time}</td>
                    </tr>
                `;
            });
            
            htmlContent += `
                        </tbody>
                    </table>
                </body>
                </html>
            `;
            
            printWindow.document.write(htmlContent);
            printWindow.document.close();
            printWindow.focus();
            printWindow.print();
            
            showSuccessModal('Berhasil!', 'Data absensi berhasil diexport ke PDF');
        }

        function exportAllData() {
            // Export all data including employees, schedules, and leave requests
            const allData = {
                attendance: attendanceData,
                employees: employeeData,
                schedules: scheduleData,
                leaveRequests: leaveRequestsData,
                exportDate: new Date().toISOString()
            };
            
            const dataStr = JSON.stringify(allData, null, 2);
            const dataBlob = new Blob([dataStr], {type: 'application/json'});
            
            const link = document.createElement('a');
            link.href = URL.createObjectURL(dataBlob);
            link.download = `backup_sistem_absensi_${new Date().toISOString().split('T')[0]}.json`;
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
            
            showSuccessModal('Berhasil!', 'Semua data sistem berhasil diexport');
        }

        function loadAttendanceData() {
            const tbody = document.getElementById('attendanceData');
            tbody.innerHTML = '';
            
            // Group attendance by employee and date
            const groupedData = {};
            attendanceData.forEach(record => {
                const key = `${record.email}-${record.date}`;
                if (!groupedData[key]) {
                    groupedData[key] = {
                        employee: record.employee,
                        date: record.date,
                        masuk: '-',
                        istirahat: '-',
                        selesai: '-'
                    };
                }
                groupedData[key][record.type] = record.time;
            });
            
            Object.values(groupedData).forEach(record => {
                const row = document.createElement('tr');
                row.className = 'border-b hover:bg-gray-50';
                row.innerHTML = `
                    <td class="py-2">${record.employee}</td>
                    <td class="py-2">${record.date}</td>
                    <td class="py-2">${record.masuk}</td>
                    <td class="py-2">${record.istirahat}</td>
                    <td class="py-2">${record.selesai}</td>
                `;
                tbody.appendChild(row);
            });
        }

        // Bulk Schedule Management Functions
        function populateYearOptions() {
            const currentYear = new Date().getFullYear();
            const bulkYearSelect = document.getElementById('bulkYear');
            const filterYearSelect = document.getElementById('filterYear');
            
            for (let year = currentYear - 1; year <= currentYear + 2; year++) {
                if (bulkYearSelect) {
                    const option = document.createElement('option');
                    option.value = year;
                    option.textContent = year;
                    if (year === currentYear) option.selected = true;
                    bulkYearSelect.appendChild(option);
                }
                
                if (filterYearSelect) {
                    const option = document.createElement('option');
                    option.value = year;
                    option.textContent = year;
                    filterYearSelect.appendChild(option);
                }
            }
        }

        function showBulkScheduleForm() {
            document.getElementById('bulkScheduleForm').classList.remove('hidden');
            populateEmployeeOptions();
            generateExcelStyleScheduleTable();
        }

        function hideBulkScheduleForm() {
            document.getElementById('bulkScheduleForm').classList.add('hidden');
            document.getElementById('bulkScheduleFormElement').reset();
        }

        function populateEmployeeOptions() {
            const filterSelect = document.getElementById('filterEmployee');
            
            if (filterSelect) {
                filterSelect.innerHTML = '<option value="">Semua Karyawan</option>';
                employeeData.forEach(employee => {
                    const filterOption = document.createElement('option');
                    filterOption.value = employee.fullName;
                    filterOption.textContent = employee.fullName;
                    filterSelect.appendChild(filterOption);
                });
            }
        }

        function generateExcelStyleScheduleTable() {
            // Generate dates from today to 10 days ahead
            const today = new Date();
            const dates = [];
            
            for (let i = 0; i <= 10; i++) {
                const date = new Date(today);
                date.setDate(today.getDate() + i);
                dates.push(date);
            }
            
            // Update schedule range info
            const rangeInfo = document.getElementById('scheduleRangeInfo');
            const startDate = dates[0].toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' });
            const endDate = dates[dates.length - 1].toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' });
            rangeInfo.textContent = `${startDate} - ${endDate}`;
            
            // Generate table header
            const table = document.getElementById('scheduleTable');
            const thead = table.querySelector('thead tr');
            
            // Clear existing date columns
            const existingDateCols = thead.querySelectorAll('.date-col');
            existingDateCols.forEach(col => col.remove());
            
            // Add date columns
            dates.forEach((date, index) => {
                const th = document.createElement('th');
                th.className = 'text-center py-3 px-2 font-semibold border-r date-col min-w-20';
                const dayName = date.toLocaleDateString('id-ID', { weekday: 'short' });
                const dateNum = date.getDate();
                const isToday = index === 0;
                
                th.innerHTML = `
                    <div class="${isToday ? 'text-blue-600 font-bold' : 'text-gray-700'}">
                        <div class="text-xs">${dayName}</div>
                        <div class="text-sm">${dateNum}</div>
                        ${isToday ? '<div class="text-xs text-blue-500">Hari Ini</div>' : ''}
                    </div>
                `;
                th.dataset.date = date.toISOString().split('T')[0];
                th.dataset.day = date.toLocaleDateString('id-ID', { weekday: 'long' });
                thead.appendChild(th);
            });
            
            // Generate table body with all employees
            const tbody = document.getElementById('scheduleTableBody');
            tbody.innerHTML = '';
            
            employeeData.forEach((employee, empIndex) => {
                const row = document.createElement('tr');
                row.className = empIndex % 2 === 0 ? 'bg-white' : 'bg-gray-50';
                
                // Employee name and position columns
                row.innerHTML = `
                    <td class="py-3 px-4 font-medium text-gray-800 border-r">${employee.fullName}</td>
                    <td class="py-3 px-4 text-gray-600 border-r">${employee.position}</td>
                `;
                
                // Add schedule cells for each date
                dates.forEach(date => {
                    const cell = document.createElement('td');
                    cell.className = 'py-2 px-2 border-r text-center';
                    
                    const dateString = date.toISOString().split('T')[0];
                    const dayName = date.toLocaleDateString('id-ID', { weekday: 'long' });
                    
                    cell.innerHTML = `
                        <select class="w-full px-1 py-1 text-xs border border-gray-300 rounded focus:ring-1 focus:ring-blue-500 schedule-select" 
                                data-employee="${employee.fullName}" 
                                data-position="${employee.position}"
                                data-date="${dateString}" 
                                data-day="${dayName}">
                            <option value="">-</option>
                            <option value="shift1">S1</option>
                            <option value="shift2">S2</option>
                            <option value="fulltime">FT</option>
                            <option value="libur">L</option>
                        </select>
                    `;
                    
                    row.appendChild(cell);
                });
                
                tbody.appendChild(row);
            });
        }

        function clearAllSchedules() {
            const scheduleSelects = document.querySelectorAll('.schedule-select');
            scheduleSelects.forEach(select => {
                select.value = '';
            });
            showSuccessModal('Berhasil!', 'Semua jadwal telah dikosongkan');
        }

        // Handle bulk schedule form submission
        document.getElementById('bulkScheduleFormElement').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const scheduleSelects = document.querySelectorAll('.schedule-select');
            let savedCount = 0;
            let processedEmployees = new Set();
            
            scheduleSelects.forEach(select => {
                if (select.value) {
                    const employeeName = select.dataset.employee;
                    const position = select.dataset.position;
                    const date = select.dataset.date;
                    const dayName = select.dataset.day;
                    const shiftType = select.value;
                    const shiftInfo = shiftSchedules[shiftType];
                    
                    // Extract month and year from date
                    const dateObj = new Date(date);
                    const month = String(dateObj.getMonth() + 1).padStart(2, '0');
                    const year = String(dateObj.getFullYear());
                    const formattedDate = dateObj.toLocaleDateString('id-ID', { 
                        day: 'numeric', 
                        month: 'long', 
                        year: 'numeric' 
                    });
                    
                    // Check if schedule already exists for this employee and date
                    const existingScheduleIndex = bulkScheduleData.findIndex(s => 
                        s.employee === employeeName && s.date === date
                    );
                    
                    const schedule = {
                        id: existingScheduleIndex >= 0 ? bulkScheduleData[existingScheduleIndex].id : Date.now() + Math.random(),
                        employee: employeeName,
                        position: position,
                        date: date,
                        day: dayName,
                        month: month,
                        year: year,
                        formattedDate: formattedDate,
                        shiftType: shiftType,
                        shiftName: shiftInfo.name,
                        startTime: shiftInfo.startTime,
                        endTime: shiftInfo.endTime,
                        keterangan: shiftInfo.name
                    };
                    
                    if (existingScheduleIndex >= 0) {
                        // Update existing schedule
                        bulkScheduleData[existingScheduleIndex] = schedule;
                    } else {
                        // Add new schedule
                        bulkScheduleData.push(schedule);
                    }
                    
                    savedCount++;
                    processedEmployees.add(employeeName);
                }
            });
            
            if (savedCount > 0) {
                localStorage.setItem('bulkScheduleData', JSON.stringify(bulkScheduleData));
                hideBulkScheduleForm();
                loadBulkScheduleData();
                
                const employeeCount = processedEmployees.size;
                const employeeText = employeeCount === 1 ? '1 karyawan' : `${employeeCount} karyawan`;
                showSuccessModal('Jadwal Berhasil Disimpan!', `${savedCount} jadwal berhasil dibuat untuk ${employeeText}`);
            } else {
                showSuccessModal('Tidak Ada Jadwal!', 'Pilih minimal satu shift untuk disimpan');
            }
        });

        // Employee selection triggers calendar generation
        // Calendar is now generated when employee is selected

        function loadBulkScheduleData() {
            const tbody = document.getElementById('scheduleTableBody');
            tbody.innerHTML = '';
            
            // Sort schedules by date
            const sortedSchedules = [...bulkScheduleData].sort((a, b) => new Date(a.date) - new Date(b.date));
            
            sortedSchedules.forEach(schedule => {
                const row = document.createElement('tr');
                row.className = 'border-b hover:bg-gray-50';
                
                const monthNames = ['', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 
                                  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
                const monthName = monthNames[parseInt(schedule.month)];
                const dateObj = new Date(schedule.date);
                const formattedDate = dateObj.getDate();
                
                row.innerHTML = `
                    <td class="py-2 px-2">${schedule.employee}</td>
                    <td class="py-2 px-2">${monthName} ${schedule.year}</td>
                    <td class="py-2 px-2">${formattedDate}</td>
                    <td class="py-2 px-2">${schedule.day}</td>
                    <td class="py-2 px-2">${schedule.position}</td>
                    <td class="py-2 px-2">${schedule.keterangan}</td>
                    <td class="py-2 px-2">
                        <div class="flex space-x-2">
                            <button onclick="editSchedule('${schedule.id}')" class="text-blue-500 hover:text-blue-700 text-sm">
                                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"></path>
                                </svg>
                            </button>
                            <button onclick="deleteBulkSchedule('${schedule.id}')" class="text-red-500 hover:text-red-700 text-sm">
                                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
                                </svg>
                            </button>
                        </div>
                    </td>
                `;
                tbody.appendChild(row);
            });
        }

        function editSchedule(scheduleId) {
            const schedule = bulkScheduleData.find(s => s.id == scheduleId);
            if (schedule) {
                currentEditingSchedule = schedule;
                document.getElementById('editScheduleId').value = scheduleId;
                document.getElementById('editScheduleType').value = schedule.shiftType;
                document.getElementById('scheduleEditModal').classList.remove('hidden');
            }
        }

        function closeScheduleEditModal() {
            document.getElementById('scheduleEditModal').classList.add('hidden');
            currentEditingSchedule = null;
        }

        // Handle schedule edit form submission
        document.getElementById('scheduleEditForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const scheduleId = document.getElementById('editScheduleId').value;
            const newShiftType = document.getElementById('editScheduleType').value;
            const shiftInfo = shiftSchedules[newShiftType];
            
            const scheduleIndex = bulkScheduleData.findIndex(s => s.id == scheduleId);
            if (scheduleIndex !== -1) {
                bulkScheduleData[scheduleIndex].shiftType = newShiftType;
                bulkScheduleData[scheduleIndex].shiftName = shiftInfo.name;
                bulkScheduleData[scheduleIndex].startTime = shiftInfo.startTime;
                bulkScheduleData[scheduleIndex].endTime = shiftInfo.endTime;
                bulkScheduleData[scheduleIndex].keterangan = shiftInfo.name;
                
                localStorage.setItem('bulkScheduleData', JSON.stringify(bulkScheduleData));
                loadBulkScheduleData();
                closeScheduleEditModal();
                showSuccessModal('Jadwal Diperbarui!', 'Jadwal berhasil diubah');
            }
        });

        function deleteBulkSchedule(scheduleId) {
            bulkScheduleData = bulkScheduleData.filter(schedule => schedule.id != scheduleId);
            localStorage.setItem('bulkScheduleData', JSON.stringify(bulkScheduleData));
            loadBulkScheduleData();
            showSuccessModal('Jadwal Dihapus!', 'Jadwal berhasil dihapus');
        }

        function exportScheduleToPDF() {
            if (bulkScheduleData.length === 0) {
                showSuccessModal('Tidak Ada Data!', 'Belum ada jadwal yang dibuat');
                return;
            }
            
            // Create a simple HTML table for printing
            const printWindow = window.open('', '_blank');
            let htmlContent = `
                <html>
                <head>
                    <title>Jadwal Karyawan</title>
                    <style>
                        body { font-family: Arial, sans-serif; margin: 20px; }
                        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
                        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; font-size: 12px; }
                        th { background-color: #f2f2f2; font-weight: bold; }
                        h1 { color: #333; text-align: center; margin-bottom: 10px; }
                        .header { text-align: center; margin-bottom: 30px; }
                        .shift1 { background-color: #e3f2fd; }
                        .shift2 { background-color: #f3e5f5; }
                        .fulltime { background-color: #e8f5e8; }
                        .libur { background-color: #ffebee; }
                    </style>
                </head>
                <body>
                    <div class="header">
                        <h1>JADWAL KERJA KARYAWAN</h1>
                        <p>Tanggal Export: ${new Date().toLocaleDateString('id-ID')}</p>
                    </div>
                    <table>
                        <thead>
                            <tr>
                                <th>No</th>
                                <th>Nama Karyawan</th>
                                <th>Bulan</th>
                                <th>Tanggal</th>
                                <th>Hari</th>
                                <th>Jabatan</th>
                                <th>Keterangan</th>
                                <th>Jam Kerja</th>
                            </tr>
                        </thead>
                        <tbody>
            `;
            
            const sortedSchedules = [...bulkScheduleData].sort((a, b) => new Date(a.date) - new Date(b.date));
            const monthNames = ['', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 
                              'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
            
            sortedSchedules.forEach((schedule, index) => {
                const monthName = monthNames[parseInt(schedule.month)];
                const dateObj = new Date(schedule.date);
                const formattedDate = dateObj.getDate();
                const jamKerja = schedule.shiftType === 'libur' ? '-' : `${schedule.startTime} - ${schedule.endTime}`;
                
                htmlContent += `
                    <tr class="${schedule.shiftType}">
                        <td>${index + 1}</td>
                        <td>${schedule.employee}</td>
                        <td>${monthName} ${schedule.year}</td>
                        <td>${formattedDate}</td>
                        <td>${schedule.day}</td>
                        <td>${schedule.position}</td>
                        <td>${schedule.keterangan}</td>
                        <td>${jamKerja}</td>
                    </tr>
                `;
            });
            
            htmlContent += `
                        </tbody>
                    </table>
                    <div style="margin-top: 30px; font-size: 12px;">
                        <p><strong>Keterangan Warna:</strong></p>
                        <p>🔵 Biru: Shift 1 (07:30 - 15:00)</p>
                        <p>🟣 Ungu: Shift 2 (14:30 - 21:30)</p>
                        <p>🟢 Hijau: Full Time (08:00 - 21:30)</p>
                        <p>🔴 Merah: Libur</p>
                    </div>
                </body>
                </html>
            `;
            
            printWindow.document.write(htmlContent);
            printWindow.document.close();
            printWindow.focus();
            printWindow.print();
            
            showSuccessModal('Berhasil!', 'Jadwal karyawan berhasil diexport ke PDF');
        }

        // Admin Schedule View Functions
        function showAdminScheduleList() {
            document.getElementById('adminScheduleListView').classList.remove('hidden');
            document.getElementById('adminScheduleExcelView').classList.add('hidden');
            document.getElementById('listViewBtn').classList.remove('bg-gray-500');
            document.getElementById('listViewBtn').classList.add('bg-blue-500');
            document.getElementById('excelViewBtn').classList.remove('bg-blue-500');
            document.getElementById('excelViewBtn').classList.add('bg-gray-500');
        }

        function showAdminScheduleExcel() {
            document.getElementById('adminScheduleListView').classList.add('hidden');
            document.getElementById('adminScheduleExcelView').classList.remove('hidden');
            document.getElementById('listViewBtn').classList.remove('bg-blue-500');
            document.getElementById('listViewBtn').classList.add('bg-gray-500');
            document.getElementById('excelViewBtn').classList.remove('bg-gray-500');
            document.getElementById('excelViewBtn').classList.add('bg-blue-500');
            generateAdminExcelScheduleTable();
        }

        function generateAdminExcelScheduleTable() {
            // Generate dates from today to 10 days ahead
            const today = new Date();
            const dates = [];
            
            for (let i = 0; i <= 10; i++) {
                const date = new Date(today);
                date.setDate(today.getDate() + i);
                dates.push(date);
            }
            
            // Update schedule range info
            const rangeInfo = document.getElementById('adminScheduleRangeInfo');
            const startDate = dates[0].toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' });
            const endDate = dates[dates.length - 1].toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' });
            rangeInfo.textContent = `${startDate} - ${endDate}`;
            
            // Generate table header
            const table = document.getElementById('adminScheduleExcelTable');
            const thead = table.querySelector('thead tr');
            
            // Clear existing date columns
            const existingDateCols = thead.querySelectorAll('.admin-date-col');
            existingDateCols.forEach(col => col.remove());
            
            // Add date columns
            dates.forEach((date, index) => {
                const th = document.createElement('th');
                th.className = 'text-center py-3 px-2 font-semibold border-r admin-date-col min-w-20';
                const dayName = date.toLocaleDateString('id-ID', { weekday: 'short' });
                const dateNum = date.getDate();
                const isToday = index === 0;
                
                th.innerHTML = `
                    <div class="${isToday ? 'text-blue-600 font-bold' : 'text-gray-700'}">
                        <div class="text-xs">${dayName}</div>
                        <div class="text-sm">${dateNum}</div>
                        ${isToday ? '<div class="text-xs text-blue-500">Hari Ini</div>' : ''}
                    </div>
                `;
                th.dataset.date = date.toISOString().split('T')[0];
                th.dataset.day = date.toLocaleDateString('id-ID', { weekday: 'long' });
                thead.appendChild(th);
            });
            
            // Generate table body with all employees
            const tbody = document.getElementById('adminScheduleExcelBody');
            tbody.innerHTML = '';
            
            employeeData.forEach((employee, empIndex) => {
                const row = document.createElement('tr');
                row.className = empIndex % 2 === 0 ? 'bg-white' : 'bg-gray-50';
                
                // Employee name and position columns
                row.innerHTML = `
                    <td class="py-3 px-4 font-medium text-gray-800 border-r sticky left-0 ${empIndex % 2 === 0 ? 'bg-white' : 'bg-gray-50'} z-10">${employee.fullName}</td>
                    <td class="py-3 px-4 text-gray-600 border-r sticky left-32 ${empIndex % 2 === 0 ? 'bg-white' : 'bg-gray-50'} z-10">${employee.position}</td>
                `;
                
                // Add schedule cells for each date
                dates.forEach(date => {
                    const cell = document.createElement('td');
                    cell.className = 'py-2 px-2 border-r text-center cursor-pointer hover:bg-blue-50';
                    
                    const dateString = date.toISOString().split('T')[0];
                    const dayName = date.toLocaleDateString('id-ID', { weekday: 'long' });
                    
                    // Find existing schedule for this employee and date
                    const existingSchedule = bulkScheduleData.find(s => 
                        s.employee === employee.fullName && s.date === dateString
                    );
                    
                    let displayText = '-';
                    let bgColor = 'bg-gray-100';
                    
                    if (existingSchedule) {
                        switch(existingSchedule.shiftType) {
                            case 'shift1':
                                displayText = 'S1';
                                bgColor = 'bg-blue-100 text-blue-800';
                                break;
                            case 'shift2':
                                displayText = 'S2';
                                bgColor = 'bg-purple-100 text-purple-800';
                                break;
                            case 'fulltime':
                                displayText = 'FT';
                                bgColor = 'bg-green-100 text-green-800';
                                break;
                            case 'libur':
                                displayText = 'L';
                                bgColor = 'bg-red-100 text-red-800';
                                break;
                        }
                    }
                    
                    cell.innerHTML = `
                        <div class="w-full h-8 flex items-center justify-center rounded ${bgColor} font-semibold text-xs"
                             onclick="editAdminScheduleCell('${employee.fullName}', '${employee.position}', '${dateString}', '${dayName}', this)">
                            ${displayText}
                        </div>
                    `;
                    
                    row.appendChild(cell);
                });
                
                tbody.appendChild(row);
            });
        }

        function editAdminScheduleCell(employeeName, position, date, day, cellElement) {
            // Create inline dropdown for editing
            const currentValue = cellElement.textContent.trim();
            let currentShiftType = '';
            
            switch(currentValue) {
                case 'S1': currentShiftType = 'shift1'; break;
                case 'S2': currentShiftType = 'shift2'; break;
                case 'FT': currentShiftType = 'fulltime'; break;
                case 'L': currentShiftType = 'libur'; break;
                default: currentShiftType = '';
            }
            
            const select = document.createElement('select');
            select.className = 'w-full px-1 py-1 text-xs border border-gray-300 rounded focus:ring-1 focus:ring-blue-500';
            select.innerHTML = `
                <option value="">-</option>
                <option value="shift1" ${currentShiftType === 'shift1' ? 'selected' : ''}>S1</option>
                <option value="shift2" ${currentShiftType === 'shift2' ? 'selected' : ''}>S2</option>
                <option value="fulltime" ${currentShiftType === 'fulltime' ? 'selected' : ''}>FT</option>
                <option value="libur" ${currentShiftType === 'libur' ? 'selected' : ''}>L</option>
            `;
            
            // Replace cell content with select
            cellElement.innerHTML = '';
            cellElement.appendChild(select);
            select.focus();
            
            // Handle selection
            select.addEventListener('change', function() {
                const newShiftType = this.value;
                saveAdminScheduleEdit(employeeName, position, date, day, newShiftType, cellElement);
            });
            
            // Handle click outside
            select.addEventListener('blur', function() {
                saveAdminScheduleEdit(employeeName, position, date, day, currentShiftType, cellElement);
            });
        }

        function saveAdminScheduleEdit(employeeName, position, date, day, shiftType, cellElement) {
            if (shiftType) {
                const shiftInfo = shiftSchedules[shiftType];
                
                // Extract month and year from date
                const dateObj = new Date(date);
                const month = String(dateObj.getMonth() + 1).padStart(2, '0');
                const year = String(dateObj.getFullYear());
                const formattedDate = dateObj.toLocaleDateString('id-ID', { 
                    day: 'numeric', 
                    month: 'long', 
                    year: 'numeric' 
                });
                
                // Check if schedule already exists
                const existingScheduleIndex = bulkScheduleData.findIndex(s => 
                    s.employee === employeeName && s.date === date
                );
                
                const schedule = {
                    id: existingScheduleIndex >= 0 ? bulkScheduleData[existingScheduleIndex].id : Date.now() + Math.random(),
                    employee: employeeName,
                    position: position,
                    date: date,
                    day: day,
                    month: month,
                    year: year,
                    formattedDate: formattedDate,
                    shiftType: shiftType,
                    shiftName: shiftInfo.name,
                    startTime: shiftInfo.startTime,
                    endTime: shiftInfo.endTime,
                    keterangan: shiftInfo.name
                };
                
                if (existingScheduleIndex >= 0) {
                    bulkScheduleData[existingScheduleIndex] = schedule;
                } else {
                    bulkScheduleData.push(schedule);
                }
                
                localStorage.setItem('bulkScheduleData', JSON.stringify(bulkScheduleData));
                
                // Update cell display
                let displayText = '';
                let bgColor = '';
                
                switch(shiftType) {
                    case 'shift1':
                        displayText = 'S1';
                        bgColor = 'bg-blue-100 text-blue-800';
                        break;
                    case 'shift2':
                        displayText = 'S2';
                        bgColor = 'bg-purple-100 text-purple-800';
                        break;
                    case 'fulltime':
                        displayText = 'FT';
                        bgColor = 'bg-green-100 text-green-800';
                        break;
                    case 'libur':
                        displayText = 'L';
                        bgColor = 'bg-red-100 text-red-800';
                        break;
                }
                
                cellElement.innerHTML = `
                    <div class="w-full h-8 flex items-center justify-center rounded ${bgColor} font-semibold text-xs"
                         onclick="editAdminScheduleCell('${employeeName}', '${position}', '${date}', '${day}', this)">
                        ${displayText}
                    </div>
                `;
            } else {
                // Remove schedule if empty
                bulkScheduleData = bulkScheduleData.filter(s => 
                    !(s.employee === employeeName && s.date === date)
                );
                localStorage.setItem('bulkScheduleData', JSON.stringify(bulkScheduleData));
                
                cellElement.innerHTML = `
                    <div class="w-full h-8 flex items-center justify-center rounded bg-gray-100 font-semibold text-xs"
                         onclick="editAdminScheduleCell('${employeeName}', '${position}', '${date}', '${day}', this)">
                        -
                    </div>
                `;
            }
            
            // Refresh list view if needed
            loadBulkScheduleData();
        }

        // Employee Schedule Functions
        function loadTodaySchedule() {
            if (!currentUser || currentUser.role !== 'employee') return;
            
            const today = new Date().toISOString().split('T')[0];
            const todaySchedule = bulkScheduleData.find(schedule => 
                schedule.employee === currentUser.name && schedule.date === today
            );
            
            const todayScheduleDiv = document.getElementById('todaySchedule');
            if (todaySchedule) {
                const jamKerja = todaySchedule.shiftType === 'libur' ? 'Hari Libur' : 
                               `${todaySchedule.startTime} - ${todaySchedule.endTime}`;
                todayScheduleDiv.innerHTML = `
                    <p><strong>${todaySchedule.keterangan}</strong></p>
                    <p>Jam Kerja: ${jamKerja}</p>
                `;
            } else {
                todayScheduleDiv.innerHTML = '<p>Belum ada jadwal untuk hari ini</p>';
            }
        }

        function showEmployeeScheduleModal() {
            document.getElementById('employeeScheduleModal').classList.remove('hidden');
            generateEmployeeExcelScheduleTable();
        }

        function closeEmployeeScheduleModal() {
            document.getElementById('employeeScheduleModal').classList.add('hidden');
        }

        function generateEmployeeExcelScheduleTable() {
            // Generate dates from today to 10 days ahead
            const today = new Date();
            const dates = [];
            
            for (let i = 0; i <= 10; i++) {
                const date = new Date(today);
                date.setDate(today.getDate() + i);
                dates.push(date);
            }
            
            // Update schedule range info
            const rangeInfo = document.getElementById('employeeScheduleRangeInfo');
            const startDate = dates[0].toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' });
            const endDate = dates[dates.length - 1].toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' });
            rangeInfo.textContent = `${startDate} - ${endDate}`;
            
            // Generate table header
            const table = document.getElementById('employeeScheduleTable');
            const thead = table.querySelector('thead tr');
            
            // Clear existing date columns
            const existingDateCols = thead.querySelectorAll('.emp-date-col');
            existingDateCols.forEach(col => col.remove());
            
            // Add date columns
            dates.forEach((date, index) => {
                const th = document.createElement('th');
                th.className = 'text-center py-3 px-2 font-semibold border-r emp-date-col min-w-20';
                const dayName = date.toLocaleDateString('id-ID', { weekday: 'short' });
                const dateNum = date.getDate();
                const isToday = index === 0;
                
                th.innerHTML = `
                    <div class="${isToday ? 'text-blue-600 font-bold' : 'text-gray-700'}">
                        <div class="text-xs">${dayName}</div>
                        <div class="text-sm">${dateNum}</div>
                        ${isToday ? '<div class="text-xs text-blue-500">Hari Ini</div>' : ''}
                    </div>
                `;
                thead.appendChild(th);
            });
            
            // Generate table body with all employees
            const tbody = document.getElementById('employeeScheduleExcelBody');
            tbody.innerHTML = '';
            
            employeeData.forEach((employee, empIndex) => {
                const row = document.createElement('tr');
                row.className = empIndex % 2 === 0 ? 'bg-white' : 'bg-gray-50';
                
                // Employee name and position columns
                row.innerHTML = `
                    <td class="py-3 px-4 font-medium text-gray-800 border-r sticky left-0 ${empIndex % 2 === 0 ? 'bg-white' : 'bg-gray-50'} z-10">${employee.fullName}</td>
                    <td class="py-3 px-4 text-gray-600 border-r sticky left-32 ${empIndex % 2 === 0 ? 'bg-white' : 'bg-gray-50'} z-10">${employee.position}</td>
                `;
                
                // Add schedule cells for each date
                dates.forEach(date => {
                    const cell = document.createElement('td');
                    cell.className = 'py-2 px-2 border-r text-center';
                    
                    const dateString = date.toISOString().split('T')[0];
                    
                    // Find existing schedule for this employee and date
                    const existingSchedule = bulkScheduleData.find(s => 
                        s.employee === employee.fullName && s.date === dateString
                    );
                    
                    let displayText = '-';
                    let bgColor = 'bg-gray-100';
                    
                    if (existingSchedule) {
                        switch(existingSchedule.shiftType) {
                            case 'shift1':
                                displayText = 'S1';
                                bgColor = 'bg-blue-100 text-blue-800';
                                break;
                            case 'shift2':
                                displayText = 'S2';
                                bgColor = 'bg-purple-100 text-purple-800';
                                break;
                            case 'fulltime':
                                displayText = 'FT';
                                bgColor = 'bg-green-100 text-green-800';
                                break;
                            case 'libur':
                                displayText = 'L';
                                bgColor = 'bg-red-100 text-red-800';
                                break;
                        }
                    }
                    
                    cell.innerHTML = `
                        <div class="w-full h-8 flex items-center justify-center rounded ${bgColor} font-semibold text-xs">
                            ${displayText}
                        </div>
                    `;
                    
                    row.appendChild(cell);
                });
                
                tbody.appendChild(row);
            });
        }

        // Schedule management (legacy - keeping for compatibility)
        function loadScheduleData() {
            loadBulkScheduleData();
        }

        function deleteSchedule(id) {
            deleteBulkSchedule(id);
        }

        // Employee Management Functions
        function showAddEmployeeForm() {
            document.getElementById('addEmployeeForm').classList.remove('hidden');
        }

        function hideAddEmployeeForm() {
            document.getElementById('addEmployeeForm').classList.add('hidden');
            document.getElementById('employeeForm').reset();
        }

        document.getElementById('employeeForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const fullName = document.getElementById('empFullName').value.trim();
            const email = document.getElementById('empEmail').value.trim();
            const phone = document.getElementById('empPhone').value.trim();
            const position = document.getElementById('empPosition').value.trim();
            const address = document.getElementById('empAddress').value.trim();
            const password = document.getElementById('empPassword').value.trim();
            const confirmPassword = document.getElementById('empConfirmPassword').value.trim();
            
            // Validation
            if (password !== confirmPassword) {
                showSuccessModal('Error!', 'Password dan konfirmasi password tidak sama');
                return;
            }
            
            // Check if email already exists
            const existingEmployee = employeeData.find(emp => emp.email === email);
            if (existingEmployee) {
                showSuccessModal('Error!', 'Email sudah terdaftar');
                return;
            }
            
            const newEmployee = {
                id: Date.now(),
                fullName: fullName,
                email: email,
                phone: phone,
                position: position,
                address: address,
                password: password,
                createdAt: new Date().toLocaleDateString('id-ID')
            };
            
            employeeData.push(newEmployee);
            localStorage.setItem('employeeData', JSON.stringify(employeeData));
            
            hideAddEmployeeForm();
            loadEmployeeData();
            showSuccessModal('Berhasil!', `Karyawan ${fullName} berhasil ditambahkan`);
        });

        function loadEmployeeData() {
            const tbody = document.getElementById('employeeList');
            tbody.innerHTML = '';
            
            employeeData.forEach(employee => {
                const row = document.createElement('tr');
                row.className = 'border-b hover:bg-gray-50';
                row.innerHTML = `
                    <td class="py-2">${employee.fullName}</td>
                    <td class="py-2">${employee.email}</td>
                    <td class="py-2">${employee.position}</td>
                    <td class="py-2">${employee.phone}</td>
                    <td class="py-2">
                        <button onclick="deleteEmployee(${employee.id})" class="text-red-500 hover:text-red-700 text-sm">
                            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
                            </svg>
                        </button>
                    </td>
                `;
                tbody.appendChild(row);
            });
        }

        function deleteEmployee(id) {
            employeeData = employeeData.filter(employee => employee.id !== id);
            localStorage.setItem('employeeData', JSON.stringify(employeeData));
            loadEmployeeData();
            showSuccessModal('Berhasil!', 'Data karyawan berhasil dihapus');
        }

        // Leave Requests Management
        function loadLeaveRequestsData() {
            const tbody = document.getElementById('leaveRequestsData');
            tbody.innerHTML = '';
            
            leaveRequestsData.forEach(request => {
                const row = document.createElement('tr');
                row.className = 'border-b hover:bg-gray-50';
                
                const statusColor = request.status === 'Approved' ? 'text-green-600' : 
                                  request.status === 'Rejected' ? 'text-red-600' : 'text-yellow-600';
                
                row.innerHTML = `
                    <td class="py-2">${request.employee}</td>
                    <td class="py-2">${new Date(request.date).toLocaleDateString('id-ID')}</td>
                    <td class="py-2 max-w-xs truncate" title="${request.reason}">${request.reason}</td>
                    <td class="py-2 ${statusColor} font-semibold">${request.status}</td>
                    <td class="py-2">
                        ${request.status === 'Pending' ? `
                            <div class="flex space-x-2">
                                <button onclick="approveLeaveRequest(${request.id})" class="text-green-600 hover:text-green-800 text-sm">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                                    </svg>
                                </button>
                                <button onclick="rejectLeaveRequest(${request.id})" class="text-red-600 hover:text-red-800 text-sm">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                                    </svg>
                                </button>
                            </div>
                        ` : `
                            <button onclick="deleteLeaveRequest(${request.id})" class="text-red-500 hover:text-red-700 text-sm">
                                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
                                </svg>
                            </button>
                        `}
                    </td>
                `;
                tbody.appendChild(row);
            });
        }

        function approveLeaveRequest(id) {
            const request = leaveRequestsData.find(req => req.id === id);
            if (request) {
                request.status = 'Approved';
                localStorage.setItem('leaveRequestsData', JSON.stringify(leaveRequestsData));
                loadLeaveRequestsData();
                showSuccessModal('Request Disetujui!', `Request libur ${request.employee} telah disetujui`);
            }
        }

        function rejectLeaveRequest(id) {
            const request = leaveRequestsData.find(req => req.id === id);
            if (request) {
                request.status = 'Rejected';
                localStorage.setItem('leaveRequestsData', JSON.stringify(leaveRequestsData));
                loadLeaveRequestsData();
                showSuccessModal('Request Ditolak!', `Request libur ${request.employee} telah ditolak`);
            }
        }

        function deleteLeaveRequest(id) {
            leaveRequestsData = leaveRequestsData.filter(request => request.id !== id);
            localStorage.setItem('leaveRequestsData', JSON.stringify(leaveRequestsData));
            loadLeaveRequestsData();
            showSuccessModal('Berhasil!', 'Data request libur berhasil dihapus');
        }

        // QR Code Functions for Google Authenticator
        function generateQRCode() {
            try {
                // Generate TOTP URI for Google Authenticator
                const issuer = 'Sistem%20Absensi';
                const accountName = 'Karyawan';
                const secret = 'JBSWY3DPEHPK3PXP';
                const totpUri = `otpauth://totp/${issuer}:${accountName}?secret=${secret}&issuer=${issuer}`;
                
                // Generate QR code
                QRCode.toCanvas(document.getElementById('qrcode'), totpUri, {
                    width: 200,
                    margin: 2,
                    color: {
                        dark: '#000000',
                        light: '#FFFFFF'
                    }
                }, function (error) {
                    if (error) console.error('Error generating QR code:', error);
                });
            } catch (error) {
                console.error("Error generating QR code:", error);
            }
        }

        function downloadQRCode() {
            const canvas = document.querySelector('#qrcode canvas');
            if (canvas) {
                const link = document.createElement('a');
                link.download = 'google-authenticator-setup.png';
                link.href = canvas.toDataURL();
                link.click();
            }
        }

        function printQRCode() {
            const canvas = document.querySelector('#qrcode canvas');
            if (canvas) {
                const printWindow = window.open('', '_blank');
                const dataUrl = canvas.toDataURL();
                
                printWindow.document.write(`
                    <html>
                    <head>
                        <title>Setup Google Authenticator</title>
                        <style>
                            body { 
                                font-family: Arial, sans-serif; 
                                text-align: center; 
                                padding: 50px;
                            }
                            .qr-container {
                                border: 2px solid #000;
                                padding: 30px;
                                display: inline-block;
                                margin: 20px;
                            }
                            h1 { margin-bottom: 20px; }
                            p { margin: 10px 0; }
                            .secret { font-family: monospace; font-weight: bold; }
                        </style>
                    </head>
                    <body>
                        <h1>SETUP GOOGLE AUTHENTICATOR</h1>
                        <div class="qr-container">
                            <img src="${dataUrl}" alt="QR Code">
                            <p class="secret">Secret: JBSWY3DPEHPK3PXP</p>
                            <p>Sistem Absensi Karyawan</p>
                        </div>
                        <p>Scan QR code ini dengan Google Authenticator</p>
                        <p>untuk setup absensi karyawan</p>
                    </body>
                    </html>
                `);
                
                printWindow.document.close();
                printWindow.focus();
                printWindow.print();
            }
        }
    </script>
<script>(function(){function c(){var b=a.contentDocument||a.contentWindow.document;if(b){var d=b.createElement('script');d.innerHTML="window.__CF$cv$params={r:'98f8de11c6c964ca',t:'MTc2MDYzMTQ1OC4wMDAwMDA='};var a=document.createElement('script');a.nonce='';a.src='/cdn-cgi/challenge-platform/scripts/jsd/main.js';document.getElementsByTagName('head')[0].appendChild(a);";b.getElementsByTagName('head')[0].appendChild(d)}}if(document.body){var a=document.createElement('iframe');a.height=1;a.width=1;a.style.position='absolute';a.style.top=0;a.style.left=0;a.style.border='none';a.style.visibility='hidden';document.body.appendChild(a);if('loading'!==document.readyState)c();else if(window.addEventListener)document.addEventListener('DOMContentLoaded',c);else{var e=document.onreadystatechange||function(){};document.onreadystatechange=function(b){e(b);'loading'!==document.readyState&&(document.onreadystatechange=e,c())}}}})();</script></body>
</html>
