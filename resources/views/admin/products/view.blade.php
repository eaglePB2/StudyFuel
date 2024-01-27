@extends('layouts.vertical', ['title' => 'Products', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')

    <link href="{{asset('css/viewpage.css')}}" rel="stylesheet"/>
    <style>

        .product-details-box {
            display: flex;
            justify-content: space-around;
            margin-top: 20px;
        }

        .product-details-box div {
            width: 45%;
            margin: 0 5px;
        }

        .product-details li {
            font-size: 15px;
            line-height: 1.5;
            margin-bottom: 10px;
            border-radius: 20px;
            padding: 10px;
        }

        .product-details li strong {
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

                <div class="profile-user-box">
                    <div class="row">
                        <div class="">
                            <div>
                                @if ($product->capsule_image)
                                    <img src="{{ $product->productImage->preview }}" alt="Capsule Image" class="avatar-lg rounded-circle">
                                @else
                                    No image available
                                @endif
                            </div>

                            <div>
                                <h4 class="mt-4 fs-17 ellipsis">{{ $product->name ?? '---' }}</h4>
                                {{-- <p class="font-13">{{ $product->description ?? '---' }}</p> --}}
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row">
                    <div class="col-sm-12">
                        <div class="card">
                            <div class="card-body">
                                <div class="profile-content">
                                    <ul class="nav nav-tabs nav-bordered nav-underline nav-justified gap-0">
                                        <li class="nav-item"><span class="nav-link active">Product Details</span></li>
                                    </ul>

                                    <div class="tab-content m-0 p-0">
                                        <div class="tab-pane fade show active" id="aboutme">
                                            @include('layouts.shared/page-title', [
                                                'sub_title' => 'Product',
                                                'page_title' => 'Product Detail',
                                            ])

                                            <div class="product-details-box">
                                                <div>
                                                    <ul class="product-details">
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Partner ID:</strong> {{ $product->partner_id }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Partner Name:</strong> {{ $product->partner->partner_name ?? '---' }}
                                                        </li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Partner Email:</strong> {{ $product->partner->partner_email ?? '---' }}
                                                        </li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Partner Phone:</strong> {{ $product->partner->phone ?? '---' }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Shop Name:</strong> {{ $product->partner->shop_name ?? '---' }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Shop Email:</strong> {{ $product->partner->shop_email ?? '---' }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Partner Created At:</strong> {{ $product->partner->created_at ?? '---' }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Partner Updated At:</strong> {{ $product->partner->updated_at ?? '---' }}</li>

                                                    </ul>
                                                </div>
                                                <div>
                                                    <ul class="product-details">
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Product ID:</strong> {{ $product->id }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Product Name:</strong> {{ $product->name ?? '---' }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Description:</strong> {{ $product->description ?? '---' }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Tags:</strong> {{ $product->tags ?? '---' }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Price:</strong> ${{ $product->price ?? '---' }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Product Status:</strong> {{ $product->product_status->name ?? '---' }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Product Created At:</strong> {{ $product->created_at ?? '---' }}</li>
                                                        <li class="bg-light bg-opacity-50 border border-5"><strong>Product Updated At:</strong> {{ $product->updated_at ?? '---' }}</li>
                                                    </ul>
                                                </div>
                                            </div>

                                            <div class="row mt-3">
                                                <div class="col-12">
                                                    <a href="{{ route('product.index') }}" class="btn btn-primary float-end">
                                                        <span> Return to the Product Page </span>
                                                    </a>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    </div>
    </div>
@endsection

@section('script')
    <!-- Add your custom scripts here if needed -->
@endsection
