@extends('layouts.vertical', ['title' => 'Responsive Table', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!--Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Products', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12 float-right p-3">
            <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <button type="button" class="btn btn-primary float-end" data-bs-toggle="modal"
                        data-bs-target="#create-modal">
                        Create Product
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
                                            <th>Product ID</th>
                                            <th>Partner ID</th>
                                            <th>Partner Name</th>
                                            <th>Tags</th>
                                            <th>Description</th>
                                            <th>Price</th>
                                            <th>Offer ID</th>
                                            <th>Capsule Image</th>
                                            <th>Duration</th>
                                            <th>Status</th>
                                            <th>Created Date</th>
                                            <th>Last Modified</th>
                                            <th style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>

                                    <tbody>
                                        <tr>
                                            <td style="vertical-align: middle">1</td>
                                            <td style="vertical-align: middle">101</td>
                                            <td style="vertical-align: middle">John Doe</td>
                                            <td style="vertical-align: middle">Tag1, Tag2</td>
                                            <td style="vertical-align: middle">Product Description</td>
                                            <td style="vertical-align: middle">50</td>
                                            <td style="vertical-align: middle">$49.99</td>
                                            <td style="vertical-align: middle"><img src="capsule.jpg" alt="Capsule Image"
                                                    height="50"></td>
                                            <td style="vertical-align: middle">30 days</td>
                                            <td style="vertical-align: middle">Active</td>
                                            <td style="vertical-align: middle">2023-01-01</td>
                                            <td style="vertical-align: middle">2023-11-21</td>
                                            <td style="vertical-align: middle; width: 10rem; display: block">
                                                <div class="d-flex flex-wrap gap-2">
                                                    <button type="button" class="btn btn-light p-1"><i
                                                            class="ri-delete-bin-line"></i></button>
                                                    <button type="button" class="btn btn-light p-1" data-bs-toggle="modal"
                                                        data-bs-target="#edit-modal"><i class="ri-edit-2-line"></i></button>
                                                    <button type="button" class="btn btn-light p-1"><i
                                                            class="ri-eye-line"></i></button>
                                                </div>
                                            </td>
                                        </tr>
                                        <!-- Add more rows as needed -->
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div> <!-- end card body-->
            </div> <!-- end card -->
        </div> <!-- end row -->

        <!-- Our Modal Contents-->
        @include('admin.products.create')
        @include('admin.products.edit')
    @endsection

    @section('script')
        @vite(['resources/js/pages/datatable.init.js'])
        <script src="{{ asset('js/sweetalert2-delete.js') }}"></script>
    @endsection
