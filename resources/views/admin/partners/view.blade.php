@extends('layouts.vertical', ['title' => 'Partners', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    <link href="{{ asset('css/viewpage.css') }}" rel="stylesheet" />
    <style>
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
                    <ul class="nav nav-tabs nav-bordered nav-underline nav-justified gap-0">
                        <li class="nav-item"><span class="nav-link active">Partner Profile</span></li>
                    </ul>

                    <div class="tab-content m-0 p-0">
                        <div class="tab-pane fade show active" id="aboutme">
                            @include('layouts.shared/page-title', [
                                'sub_title' => 'Partner',
                                'page_title' => 'Profile Detail',
                            ])

                            <div class="partner-details-box">
                                <div>
                                    <ul class="partner-details">
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Partner ID:</strong> {{ $partner->id }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Partner Name(Owner):</strong> {{ $partner->partner_name ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Partner Phone(Owner):</strong> {{ $partner->phone ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Email:</strong> {{ $partner->email ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Partner Created At:</strong> {{ $partner->created_at ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Partner Updated At:</strong> {{ $partner->updated_at ?? '---' }}</li>
                                    </ul>
                                </div>
                                <div>
                                    <ul class="partner-details">
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Shop Name:</strong> {{ $partner->shop_name ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Tags:</strong> {{ $partner->tags ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Address:</strong> {{ $partner->address ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Shop Email:</strong> {{ $partner->shop_email ?? '---' }}</li>
                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Business Contact No(Shop Phone):</strong> {{ $partner->shop_phone ?? '---' }}</li>
                                        {{-- Display Business Hours --}}
                                        @foreach ($partner->businesshour as $businessHour)
                                            <li class="bg-light bg-opacity-50 border border-5"><strong>Business Hours:</strong> {{ $businessHour->start_time }} to
                                                {{ $businessHour->end_time }}
                                            </li>
                                        @endforeach
                                        {{-- End Business Hours --}}

                                        {{-- Display Rest Hours --}}
                                        @foreach ($partner->resthour as $restHour)
                                            <li class="bg-light bg-opacity-50 border border-5"><strong>Rest Hours:</strong>
                                                @if ($restHour->is_break == 1)
                                                    {{ $restHour->start_time }} to
                                                    {{ $restHour->end_time }}
                                                @else
                                                    {{ 'No Rest Hour' }}
                                                @endif
                                            </li>
                                        @endforeach
                                        {{-- End Rest Hours --}}
                                        <li class="bg-light bg-opacity-50 border border-5">
                                            <strong>Working Days:</strong>
                                            <i class="{{ $partner->days[0]->is_sunday ? 'ri-checkbox-circle-line' : '' }}"></i>{{ $partner->days[0]->is_sunday ? 'Sunday' : '' }}
                                            <i class="{{ $partner->days[0]->is_monday ? 'ri-checkbox-circle-line' : '' }}"></i>{{ $partner->days[0]->is_monday ? 'Monday' : '' }}
                                            <i class="{{ $partner->days[0]->is_tuesday ? 'ri-checkbox-circle-line' : '' }}"></i>{{ $partner->days[0]->is_tuesday ? 'Tuesday' : '' }}
                                            <i class="{{ $partner->days[0]->is_wednesday ? 'ri-checkbox-circle-line' : '' }}"></i>{{ $partner->days[0]->is_wednesday ? 'Wednesday' : '' }}
                                            <i class="{{ $partner->days[0]->is_thursday ? 'ri-checkbox-circle-line' : '' }}"></i>{{ $partner->days[0]->is_thursday ? 'Thursday' : '' }}
                                            <i class="{{ $partner->days[0]->is_friday ? 'ri-checkbox-circle-line' : '' }}"></i>{{ $partner->days[0]->is_friday ? 'Friday' : '' }}
                                            <i class="{{ $partner->days[0]->is_saturday ? 'ri-checkbox-circle-line' : '' }}"></i>{{ $partner->days[0]->is_saturday ? 'Saturday' : '' }}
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
