@extends('layouts.vertical', ['title' => 'Responsive Table', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css'])

    <!--Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Orders', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12 float-right p-3">
            <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <button type="button" class="btn btn-primary float-end" data-bs-toggle="modal"
                        data-bs-target="#create-modal">
                        Create Order
                    </button>
                </div>
            </div>
            <div class="card">
                <div class="card-body">
                    <div class="responsive-table-plugin">
                        <div class="table-rep-plugin">
                            <div class="table-responsive" data-pattern="priority-columns">
                                <table id="basic-datatable" class="table table-striped dt-responsive nowrap w-100">
                                    <thead>
                                        <tr>
                                            <th>Order ID</th>
                                            <th>Member ID</th>
                                            <th>Amount</th>
                                            <th>Total Price</th>
                                            <th>Method ID</th>
                                            <th>Status ID</th>
                                            <th>Created</th>
                                            <th>Modified</th>
                                            <th style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td style="vertical-align: middle">1</td>
                                            <td style="vertical-align: middle">123</td>
                                            <td style="vertical-align: middle">2</td>
                                            <td style="vertical-align: middle">$50.00</td>
                                            <td style="vertical-align: middle">1</td>
                                            <td style="vertical-align: middle">2</td>
                                            <td style="vertical-align: middle">2023-01-01</td>
                                            <td style="vertical-align: middle">2023-11-21</td>
                                            <td style="vertical-align: middle; width: 10rem; display: block">
                                                <div class="d-flex flex-wrap gap-2">
                                                    <button type="button" class="btn btn-light p-1"><i
                                                            class=" ri-delete-bin-line"></i> </button>
                                                    <button type="button" class="btn btn-light p-1" data-bs-toggle="modal"
                                                        data-bs-target="#edit-modal"><i class=" ri-edit-2-line"></i>
                                                    </button>
                                                    <button type="button" class="btn btn-light p-1"><i
                                                            class=" ri-eye-line"></i> </button>
                                                </div>
                                            </td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div> <!-- end card body-->
            </div> <!-- end card -->
        </div> <!-- end row -->

        <!-- Our Modal Contents-->
        @include('admin.orders.create')
        @include('admin.orders.edit')
    @endsection

    @section('script')
        @vite(['resources/js/pages/datatable.init.js'])
        <script src="{{ asset('js/sweetalert2-delete.js') }}"></script>
    @endsection
