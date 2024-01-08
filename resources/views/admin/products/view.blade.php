@extends('layouts.vertical', ['title' => 'Products', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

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
            border: 1px solid #000;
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
            <div class="profile-bg-picture" style="background-image: url('{{$product->partner->partner_image}}')">
                <span class="picture-bg-overlay"></span>
            </div>

            <div class="common-container">
                <div class="profile-user-box">
                    <div class="row">
                        <div class="">
                            <div>
                                @if ($product->capsule_image)
                                    <img src="{{ $product->productImage->preview}}" alt="Capsule Image"
                                        class="avatar-lg rounded-circle">
                                @else
                                    No image available
                                @endif
                            </div>

                            <div>
                                <h4 class="title">{{ $product->name ?? '---' }}</h4>
                                {{-- <p class="font-13">{{ $product->description ?? '---' }}</p> --}}
                            </div>
                        </div>
                    </div>
                </div>

                <div class="profile-content">
                    <ul class="nav nav-underline nav-justified gap-0">
                        <li class="nav-item"><span class="nav-link active">Product Details</span></li>
                    </ul>

                    <div class="tab-content m-0 p-0">
                        <div class="tab-pane fade show active" id="aboutme">
                            @include('layouts.shared/page-title', [
                                'sub_title' => 'Product',
                                'page_title' => 'View',
                            ])

                            <div class="product-details-box">
                                <div>
                                    <ul class="product-details">
                                        <li><strong>Partner ID:</strong> {{ $product->partner_id }}</li>
                                        <li><strong>Partner Name:</strong> {{ $product->partner->partner_name ?? '---' }}
                                        </li>
                                        <li><strong>Partner Email:</strong> {{ $product->partner->partner_email ?? '---' }}
                                        </li>
                                        <li><strong>Partner Phone:</strong> {{ $product->partner->phone ?? '---' }}</li>
                                        <li><strong>Shop Name:</strong> {{ $product->partner->shop_name ?? '---' }}</li>
                                        <li><strong>Shop Email:</strong> {{ $product->partner->shop_email ?? '---' }}</li>
                                        <li><strong>Partner Created At:</strong> {{ $product->partner->created_at ?? '---' }}</li>
                                        <li><strong>Partner Updated At:</strong> {{ $product->partner->updated_at ?? '---' }}</li>

                                    </ul>
                                </div>
                                <div>
                                    <ul class="product-details">
                                        <li><strong>Product ID:</strong> {{ $product->id }}</li>
                                        <li><strong>Product Name:</strong> {{ $product->name ?? '---' }}</li>
                                        <li><strong>Description:</strong> {{ $product->description ?? '---' }}</li>
                                        <li><strong>Tags:</strong> {{ $product->tags ?? '---' }}</li>
                                        <li><strong>Price:</strong> ${{ $product->price ?? '---' }}</li>
                                        <li><strong>Product Status:</strong> {{ $product->product_status->name ?? '---' }}</li>
                                        <li><strong>Product Created At:</strong> {{ $product->created_at ?? '---' }}</li>
                                        <li><strong>Product Updated At:</strong> {{ $product->updated_at ?? '---' }}</li>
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
@endsection

@section('script')
    <!-- Add your custom scripts here if needed -->
@endsection
