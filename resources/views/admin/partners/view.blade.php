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

        .partner-details-box {
            display: flex;
            justify-content: space-around;
            margin-top: 20px;
        }

        .partner-details-box div {
            width: 45%;
            margin: 0 5px;
        }

        .partner-details li {
            font-size: 15px;
            line-height: 1.5;
            margin-bottom: 10px;
            border: 1px solid #000;
            border-radius: 20px;
            padding: 10px;
        }

        .partner-details li strong {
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
            <div class="profile-bg-picture" style="background-image: url('/images/logo/partnerfuel/partnerfuel-logo-profile.png')">
                <span class="picture-bg-overlay"></span>
            </div>

            <div class="common-container">
                <div class="profile-user-box">
                    <div class="row">
                        <div class="">
                            <div>
                                <img src="{{ $partner->avatar->preview ?? asset('images/logo-removebg-preview') }}" alt="partner_image" class="avatar-lg rounded-circle img-fluid">
                            </div>

                            <div>
                                <h4 class="title">{{ $partner->partner_name ?? '---' }}</h4>
                                <p class="font-13">{{ $partner->shop_name ? $partner->shop_name . ' Owner' : '---' }}</p>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="profile-content">
                    <ul class="nav nav-underline nav-justified gap-0">
                        <li class="nav-item"><span class="nav-link active">Partner Profile</span></li>
                    </ul>

                    <div class="tab-content m-0 p-0">
                        <div class="tab-pane fade show active" id="aboutme">
                            @include('layouts.shared/page-title', [
                                'sub_title' => 'Partner',
                                'page_title' => 'View',
                            ])

                            <div class="partner-details-box">
                                <div>
                                    <ul class="partner-details">
                                        <li><strong>Partner ID:</strong> {{ $partner->id }}</li>
                                        <li><strong>Partner Name(Owner):</strong> {{ $partner->partner_name ?? '---' }}</li>
                                        <li><strong>Partner Phone(Owner):</strong> {{ $partner->phone ?? '---' }}</li>
                                        <li><strong>Email:</strong> {{ $partner->email ?? '---' }}</li>
                                        <li><strong>Partner Created At:</strong> {{ $partner->created_at ?? '---' }}</li>
                                        <li><strong>Partner Updated At:</strong> {{ $partner->updated_at ?? '---' }}</li>
                                    </ul>
                                </div>
                                <div>
                                    <ul class="partner-details">
                                        <li><strong>Shop Name:</strong> {{ $partner->shop_name ?? '---' }}</li>
                                        <li><strong>Tags:</strong> {{ $partner->tags ?? '---' }}</li>
                                        <li><strong>Address:</strong> {{ $partner->address ?? '---' }}</li>
                                        <li><strong>Shop Email:</strong> {{ $partner->shop_email ?? '---' }}</li>
                                        <li><strong>Business Contact No(Shop Phone):</strong> {{ $partner->shop_phone ?? '---' }}</li>
                                        {{-- Display Business Hours --}}
                                        @foreach ($partner->businesshour as $businessHour)
                                            <li><strong>Business Hours:</strong> {{ $businessHour->start_time }} to
                                                {{ $businessHour->end_time }}
                                            </li>
                                        @endforeach
                                        {{-- End Business Hours --}}

                                        {{-- Display Rest Hours --}}
                                        @foreach ($partner->resthour as $restHour)
                                            <li><strong>Rest Hours:</strong>
                                                @if($restHour->is_break == 1)
                                                {{ $restHour->start_time }} to
                                                {{ $restHour->end_time }}
                                                @else
                                                {{ 'No Rest Hour' }}
                                                @endif
                                            </li>
                                        @endforeach
                                        {{-- End Rest Hours --}}
                                            <li>
                                                <strong>Working Days:</strong>
                                                <i class="{{ $partner->days[0]->is_sunday ? 'ri-checkbox-circle-line' : ''}}"></i>{{ $partner->days[0]->is_sunday ? 'Sunday' : ''}}
                                                <i class="{{ $partner->days[0]->is_monday ? 'ri-checkbox-circle-line' : ''}}"></i>{{ $partner->days[0]->is_monday ? 'Monday' : ''}}
                                                <i class="{{ $partner->days[0]->is_tuesday ? 'ri-checkbox-circle-line' : ''}}"></i>{{ $partner->days[0]->is_tuesday ? 'Tuesday' : ''}}
                                                <i class="{{ $partner->days[0]->is_wednesday ? 'ri-checkbox-circle-line' : ''}}"></i>{{ $partner->days[0]->is_wednesday ? 'Wednesday' : ''}}
                                                <i class="{{ $partner->days[0]->is_thursday ? 'ri-checkbox-circle-line' : ''}}"></i>{{ $partner->days[0]->is_thursday ? 'Thursday' : ''}}
                                                <i class="{{ $partner->days[0]->is_friday ? 'ri-checkbox-circle-line' : ''}}"></i>{{ $partner->days[0]->is_friday ? 'Friday' : ''}}
                                                <i class="{{ $partner->days[0]->is_saturday ? 'ri-checkbox-circle-line' : ''}}"></i>{{ $partner->days[0]->is_saturday ? 'Saturday' : ''}}
                                            </li>
                                    </ul>
                                </div>
                            </div>

                            <div class="row mt-3">
                                <div class="col-12">
                                    <a href="{{ route('partner.index') }}" class="btn btn-primary float-end">
                                        <span> Return to the Partner Page </span>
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
