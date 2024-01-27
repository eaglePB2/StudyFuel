@extends('layouts.vertical', ['title' => 'Admin', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    <link href="{{ asset('css/viewpage.css') }}" rel="stylesheet" />
    <style>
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
                                <img src="{{ asset($admin->admin_image ?? 'images/logo-removebg-preview') }}" alt="admin_image" class="avatar-lg rounded-circle">
                            </div>

                            <div>
                                <h4 class="title">{{ $admin->name ?? '---' }}</h4>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="profile-content">
                    <ul class="nav nav-tabs nav-bordered nav-underline nav-justified gap-0">
                        <li class="nav-item"><span class="nav-link active">Admin Profile</span></li>
                    </ul>

                    <div class="tab-content m-0 p-0">
                        <div class="tab-pane fade show active" id="aboutme">
                            @include('layouts.shared/page-title', [
                                'sub_title' => 'Admin',
                                'page_title' => 'Profile Detail',
                            ])

                            <div class="admin-details-box">
                                <div>
                                    <ul class="admin-details">
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>ID:</strong> {{ $admin->id }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Name:</strong> {{ $admin->name ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Phone:</strong> {{ $admin->phone ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Email:</strong> {{ $admin->email ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Admin Created At:</strong> {{ $admin->created_at ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Admin Updated At:</strong> {{ $admin->updated_at ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Role ID:</strong> {{ ucfirst($admin->role->role_name) ?? '---' }}</li>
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
