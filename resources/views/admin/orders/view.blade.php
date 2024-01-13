@extends('layouts.vertical', ['title' => 'Order', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!--Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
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

        .order-details-box {
            display: flex;
            justify-content: space-around;
            margin-top: 20px;
        }

        .order-details-box div {
            width: 45%;
            margin: 0 5px;
        }

        .order-details li {
            font-size: 15px;
            line-height: 1.5;
            margin-bottom: 10px;
            border: 1px solid #000;
            border-radius: 20px;
            padding: 10px;
        }

        .order-details li strong {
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
            <div class="profile-bg-picture" style="background-image: url('/images/logo/studyfuel/studyfuel-logo-large.png')">
                <span class="picture-bg-overlay"></span>
            </div>

            <div class="common-container">
                <div class="profile-content">
                    <ul class="nav nav-underline nav-justified gap-0">
                        <li class="nav-item"><span class="nav-link active">Order Details</span></li>
                    </ul>

                    <div class="tab-content m-0 p-0">
                        <div class="tab-pane fade show active" id="aboutme">
                            @include('layouts.shared/page-title', [
                                'sub_title' => 'Order',
                                'page_title' => 'Order Summary',
                            ])

                            <div class="order-details-box">
                                <div>
                                    <ul class="order-details">
                                        <li><strong>Order ID:</strong> {{ $order->id }}</li>
                                        <li><strong>Order Status:</strong> {{ $order->order_status->name }}</li>
                                        <li><strong>Amount:</strong> {{ $order->quantity }}</li>
                                        <li><strong>Total Price:</strong> {{ $order->total_price }}</li>
                                        <li><strong>Order Created At:</strong> {{ $order->created_at ?? '---' }}</li>
                                        <li><strong>Order Updated At:</strong> {{ $order->updated_at ?? '---' }}</li>
                                    </ul>
                                </div>

                                <div>
                                    <ul class="order-details">
                                        <li><strong>Member ID:</strong> {{ $order->member_id }}</li>
                                        <li><strong>Member Name:</strong> {{ $order->member->username }}</li>
                                        <li><strong>Member Email:</strong> {{ $order->member->email }}</li>
                                        <li><strong>Member Phone:</strong> {{ $order->member->phone }}</li>
                                        <li><strong>Payment Type:</strong> {{ $order->payment_method->name }}</li>
                                        <li><strong>Payment ID:</strong> {{ $order->payment_id ?? '---' }}</li>
                                    </ul>
                                </div>
                            </div>

                            @include('layouts.shared/page-title', [
                                'sub_title' => 'Order',
                                'page_title' => 'Order Items Table',
                            ])

                            <div class="card">
                                <div class="card-body">
                                    <div class="responsive-table-plugin">
                                        <div class="table-rep-plugin">
                                            <div class="table-responsive" data-pattern="priority-columns">
                                                <table id="basic-datatable"
                                                    class="table table-striped dt-responsive nowrap w-100">
                                                    <thead>
                                                        <tr>
                                                            <th>Order Item ID</th>
                                                            <th>Product ID</th>
                                                            <th>Product Image</th>
                                                            <th>Product Name</th>
                                                            <th>Product Price</th>
                                                            <th>Product Quantity</th>
                                                            <th>Order Status</th>
                                                            <th>Partner ID</th>
                                                            <th>Shop Name (Partner)</th>
                                                            <th>Order Item Created At</th>
                                                            <th>Order Item Updated At</th>
                                                        </tr>
                                                    </thead>

                                                    <tbody>
                                                        @foreach ($order->order_items as $order)
                                                            <tr class="w-100">
                                                                <td style="vertical-align: middle">{{ $order->id }}</td>
                                                                <td style="vertical-align: middle">
                                                                    {{ $order->product_id }}
                                                                </td>
                                                                <td style="vertical-align: middle">
                                                                    <img src="{{ $order->products->productImage->preview ?? asset('images/logo-removebg-preview')}}"
                                                                        alt="product image" width="50px" height="50px">
                                                                </td>
                                                                <td style="vertical-align: middle">
                                                                    {{ $order->product_name }}
                                                                </td>
                                                                <td style="vertical-align: middle">
                                                                    {{ $order->product_price }}</td>
                                                                <td style="vertical-align: middle">
                                                                    {{ $order->product_quantity }}</td>
                                                                <td style="vertical-align: middle">
                                                                    {{ $order->order_status->name }}</td>
                                                                <td style="vertical-align: middle">
                                                                    {{ $order->partner_id }}</td>
                                                                <td style="vertical-align: middle">
                                                                    {{ $order->partner->shop_name }}</td>
                                                                <td style="vertical-align: middle">{{ $order->created_at }}
                                                                </td>
                                                                <td style="vertical-align: middle">{{ $order->updated_at }}
                                                                </td>
                                                            </tr>
                                                        @endforeach
                                                    </tbody>
                                                </table>
                                            </div>
                                        </div>
                                    </div>
                                </div> <!-- end card body-->
                            </div> <!-- end card -->

                            <div class="row mt-3">
                                <div class="col-12">
                                    <a href="{{ route('order.index') }}" class="btn btn-primary float-end">
                                        <span> Return to the Order Page </span>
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
    <!-- Add your custom scripts here -->
@endsection
