@extends('layouts.vertical', ['title' => null, 'mode' => $mode ?? '', 'demo' => $demo ?? ''])


@section('css')
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Merchant', 'page_title' => 'View'])

    <div class="row">
        <div class="card">
            <div class="card-body">

            </div> <!-- end card body-->
        </div> <!-- end card -->
    </div> <!-- end row -->
@endsection

@section('script')
@endsection
