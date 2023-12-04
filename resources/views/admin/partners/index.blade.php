@extends('layouts.vertical', ['title' => 'Responsive Table', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!--Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Partner', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12 float-right p-3">
            <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <button type="button" class="btn btn-primary float-end" data-bs-toggle="modal"
                        data-bs-target="#create-modal">
                        Create Partner
                    </button>
                </div>

            </div>
            {{-- <button type="button" class="btn btn-primary mb-1" data-bs-toggle="modal" data-bs-target="#signup-modal">Sign Up Modal</button> --}}
            <div class="card">
                <div class="card-body">
                    <div class="responsive-table-plugin">
                        <div class="table-rep-plugin">
                            <div class="table-responsive" data-pattern="priority-columns">
                                <table id="basic-datatable" class="table table-striped dt-responsive nowrap w-100">
                                    <thead>
                                        <tr>
                                            <th>Partner ID</th>
                                            <th>Partner Name</th>
                                            <th>Tags</th>
                                            <th>Shop Name</th>
                                            <th>Address</th>
                                            <th>Rating</th>
                                            <th>Created Date</th>
                                            <th>Last Modified</th>
                                            <th class="no-sort text-center" style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>


                                    <tbody>

                                        <tr class="w-100">
                                            <td style="vertical-align: middle">1</td>
                                            <td style="vertical-align: middle">John Doe</td>
                                            <td style="vertical-align: middle">Tag1, Tag2</td>
                                            <td style="vertical-align: middle">StudyFuel</td>
                                            <td style="vertical-align: middle">G1 ,Plaza Siswa</td>
                                            <td style="vertical-align: middle">4.5</td>
                                            <td style="vertical-align: middle">2023-01-01</td>
                                            <td style="vertical-align: middle">2023-11-21</td>
                                            <td style="vertical-align: middle; width: 10rem; display: block">
                                                <div class="d-flex flex-wrap gap-2 justify-content-center">
                                                    <button id="deleteButton" type="button" class="btn btn-light p-1"><i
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
    @endsection

    @section('modal')
        @include('admin.partners.create')
        @include('admin.partners.edit')
    @endsection

    @section('script')
        @vite(['resources/js/pages/datatable.init.js'])
        <script src="{{ asset('js/sweetalert2-delete.js') }}"></script>
    @endsection

    {{-- @section('script')
    @vite(['resources/js/pages/datatable.init.js', 'use-bootstrap-tag.min.js']) <!-- Add tags input JS file -->
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            const tagsFilterInput = document.getElementById('tagsFilter');
            const tagsFilter = UseBootstrapTag(tagsFilterInput);

            // You can add event listeners or customize the tagsFilter as needed.

            // Example: Log selected tags on change
            tagsFilterInput.addEventListener('change', function () {
                const selectedTags = tagsFilter.getValues();
                console.log(selectedTags);
            });
        });
    </script>
    <script src="{{ asset('js/sweetalert2-delete.js') }}"></script>
@endsection --}}
