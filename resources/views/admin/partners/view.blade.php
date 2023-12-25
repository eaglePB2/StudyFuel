@extends('layouts.vertical', ['title' => 'Partners', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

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
            padding: 20px;
            border-radius: 15px;
            background: #fff;
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.2);
        }

        .profile-user-box img.avatar-lg {
            width: 100px;
            height: 100px;
            border: 5px solid #fff;
            border-radius: 50%;
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.2);
        }

        .profile-user-box h4 {
            color: #333;
            font-size: 24px;
            font-weight: bold;
            margin-top: 20px;
        }

        .profile-user-box p {
            color: #555;
            font-size: 16px;
        }

        .profile-content {
            margin-top: 30px;
            border-radius: 15px;
            /* Add border-radius */
            background: #fff;
            /* Set the background color */
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.2);
            /* Add box shadow */
            padding: 20px;
            /* Add padding */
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
            /* Disable cursor */
        }

        .nav-underline .nav-link.active::before {
            content: '';
            position: absolute;
            width: 100%;
            height: 3px;
            background: #007bff;
            /* Your active color */
            bottom: 0;
            left: 0;
        }

        .partner-details li {
            font-size: 15px;
            line-height: 1;
            margin-bottom: 8px;
        }

        .partner-details li strong {
            font-weight: bold;
            margin-right: 5px;
        }
    </style>
@endsection

@section('content')
    <!-- start page title -->
    <div class="row">
        <div class="col-sm-12">
            <div class="profile-bg-picture" style="background-image: url('/images/bg-profile.jpg')">
                <span class="picture-bg-overlay"></span>
            </div>

            <!-- Common container for profile-user-box and profile-content -->
            <div class="common-container">
                <!-- Profile User Box -->
                <div class="profile-user-box">
                    <div class="row">
                        <div class="col-sm-6">
                            <div class="">
                                <img src="{{ asset('images/partners/' . ($partner->image ?? 'logo.png')) }}"
                                    alt="Partner Image" class="avatar-lg rounded-circle">
                            </div>
                            <div class="">
                                <h4 class="title">{{ $partner->partner_name ?? '---' }}</h4>
                                <p class="font-13">{{ $partner->shop_name ? $partner->shop_name . ' Owner' : '---' }}</p>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- About Card Body -->
                <div class="profile-content">
                    <ul class="nav nav-underline nav-justified gap-0">
                        <li class="nav-item"><span class="nav-link active">About</span></li>
                    </ul>

                    <div class="tab-content m-0 p-4">
                        <div class="tab-pane fade show active" id="aboutme">
                            @include('layouts.shared/page-title', [
                                'sub_title' => 'Partner',
                                'page_title' => 'View',
                            ])

                            <div class="card-body">
                                <h4 class="card-title">{{ $partner->partner_name ?? '---' }}</h4>
                                <ul class="partner-details">
                                    <li><strong>Partner ID:</strong> {{ $partner->id }}</li>
                                    <li><strong>Email:</strong> {{ $partner->email ?? '---' }}</li>
                                    <li><strong>Phone:</strong> {{ $partner->phone ?? '---' }}</li>
                                    <li><strong>Address:</strong> {{ $partner->address ?? '---' }}</li>
                                    <li><strong>Tags:</strong> {{ $partner->tags ?? '---' }}</li>
                                    <li><strong>Shop Name:</strong> {{ $partner->shop_name ?? '---' }}</li>
                                    <li><strong>Shop Email:</strong> {{ $partner->shop_email ?? '---' }}</li>
                                    <li><strong>Created At:</strong> {{ $partner->created_at ?? '---' }}</li>
                                    <li><strong>Updated At:</strong> {{ $partner->updated_at ?? '---' }}</li>
                                </ul>
                            </div> <!-- end card body-->

                            <!-- "Return to Partner Page" button -->
                            <div class="row mt-3">
                                <div class="col-12">
                                    <a href="{{ route('partner.index') }}" class="btn btn-primary float-end">
                                        <span> Return to the Partner Page </span>
                                    </a>
                                </div>
                            </div><!--end row -->
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <!-- end row -->
    </div>
    <!-- end common container -->
@endsection
