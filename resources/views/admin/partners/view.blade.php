@extends('layouts.vertical', ['title' => null, 'mode' => $mode ?? '', 'demo' => $demo ?? ''])


@section('css')
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Partner', 'page_title' => 'View'])

    <div class="row pb-2">
        <div class="col-9"></div>
        <div class="col-3">
                <a href="{{ route('partner.index')}}" class="btn btn-primary float-end side-nav-link">
                    <span> Return to the Partner Page </span>
                </a>
        </div>
    </div><!--end row -->
        <div class="card">
            <div class="card-body">
                <img src="{{ asset('images/partners/' . ($partner->image ?? 'logo.png')) }}" alt="Partner Image" class="img-fluid rounded mx-auto d-block" style="width: 20rem; height: 20rem">
                <div>Partner ID : {{$partner->id}}</div>
                <div>Partner Name : {{$partner->partner_name ?? '---'}}</div>
                <div>Partner Email : {{$partner->email ?? '---'}}</div>
                <div>Partner Phone : {{$partner->phone ?? '---'}}</div>
                <div>Partner Address : {{$partner->address ?? '---'}}</div>
                <div>Partner Tags : {{$partner->tags ?? '---'}}</div>
                <div>Partner Shop Name : {{$partner->shop_name ?? '---'}}</div>
                <div>Partner Shop Email : {{$partner->shop_email ?? '---'}}</div>
                <div>Partner Created At : {{ $partner->created_at ?? '---' }}</div>
                <div>Partner Updated At : {{ $partner->updated_at ?? '---' }}</div>
            </div> <!-- end card body-->
        </div> <!-- end card -->
@endsection

@section('script')
@endsection
