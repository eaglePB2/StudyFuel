@extends('layouts.vertical', ['title' => 'Admin', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    <style>
        .profile-bg-picture {
            height: 300px;
            background-size: cover;
            background-position: center;
            position: relative;
        }

        .profile-bg-picture .picture-bg-overlay {
            background: rgba(0, 0, 0, 0.5);
            position: absolute;
            top: 0;
            bottom: 0;
            left: 0;
            right: 0;
        }

        .profile-user-box {
            position: relative;
            z-index: 1;
            margin-top: -150px;
            padding: 30px;
            border-radius: 15px;
            background: #fff;
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.2);
            text-align: center;
        }

        .profile-user-box img.avatar-lg {
            width: 120px;
            height: 120px;
            border: 5px solid #fff;
            border-radius: 50%;
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.2);
        }

        .profile-user-box h4 {
            color: #333;
            font-size: 20px;
            font-weight: bold;
            margin-top: 15px;
        }

        .profile-user-box p {
            color: #555;
            font-size: 18px;
            margin-top: 10px;
        }

        .profile-content {
            margin-top: 30px;
            border-radius: 15px;
            background: #fff;
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.2);
            padding: 20px;
        }

        .nav-underline {
            background: none;
            border: none;
        }

        .nav-underline .nav-link {
            color: #333;
            font-size: 18px;
            font-weight: bold;
            border: none;
            margin-right: 20px;
            padding: 10px 0;
            position: relative;
            cursor: default;
        }

        /* Blue line */
        .nav-underline .nav-link.active::before {
            content: '';
            position: absolute;
            width: 100%;
            height: 3px;
            background: #007bff;
            bottom: 0;
            left: 0;
        }

        .admin-details-box {
            display: flex;
            justify-content: space-around;
            margin-top: 20px;
        }

        .admin-details-box div {
            width: 45%;
            margin: 0 5px;
        }

        .admin-details li {
            font-size: 15px;
            line-height: 1.5;
            margin-bottom: 10px;
            border: 1px solid #000;
            border-radius: 20px;
            padding: 10px;
        }

        .admin-details li strong {
            font-weight: bold;
            margin-right: 10px;
        }

        .btn-primary {
            font-size: 18px;
            padding: 12px 24px;
        }
    </style>
@endsection

@section('content')
    <div class="row">
        <div class="col-sm-12">
            <div class="profile-bg-picture" style="background-image: url('/images/logo/adminfuel/logo-profile.png')">
                <span class="picture-bg-overlay"></span>
            </div>

            <div class="common-container">
                <div class="profile-user-box">
                    <div class="row">
                        <div class="">
                            <div>
                                <img src="{{ asset($admin->admin_image ?? 'images/logo-removebg-preview')}}" alt="admin_image"
                                    class="avatar-lg rounded-circle">
                            </div>

                            <div>
                                <h4 class="title">{{ $admin->name ?? '---' }}</h4>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="profile-content">
                    <ul class="nav nav-underline nav-justified gap-0">
                        <li class="nav-item"><span class="nav-link active">Admin Profile</span></li>
                    </ul>

                    <div class="tab-content m-0 p-0">
                        <div class="tab-pane fade show active" id="aboutme">
                            @include('layouts.shared/page-title', [
                                'sub_title' => 'Admin',
                                'page_title' => 'View',
                            ])

                            <div class="admin-details-box">
                                <div>
                                    <ul class="admin-details">
                                        <li><strong>ID:</strong> {{ $admin->id }}</li>
                                        <li><strong>Name:</strong> {{ $admin->name ?? '---' }}</li>
                                        <li><strong>Phone:</strong> {{ $admin->phone ?? '---' }}</li>
                                        <li><strong>Email:</strong> {{ $admin->email ?? '---' }}</li>
                                        <li><strong>Admin Created At:</strong> {{ $admin->created_at ?? '---' }}</li>
                                        <li><strong>Admin Updated At:</strong> {{ $admin->updated_at ?? '---' }}</li>
                                        {{-- <li><strong>Role ID:</strong> {{ $admin->role->id ?? '---' }}</li> --}}
                                    </ul>
                                </div>
                            </div>

                            <div class="row mt-3">
                                <div class="col-12">
                                    <a href="{{ route('admin.index') }}" class="btn btn-primary float-end">
                                        <span> Return to the Admin Page </span>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
@endsection
