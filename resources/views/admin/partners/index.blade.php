@extends('layouts.vertical', ['title' => 'Responsive Table', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css'])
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
                                <table id="tech-companies-1" class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>Partner ID</th>
                                            <th>Partner Name</th>
                                            <th>Tags</th>
                                            <th>Business Name</th>
                                            <th>Location</th>
                                            <th>Rating</th>
                                            <th>Created</th>
                                            <th>Modified</th>
                                            <th style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>


                                    <tbody>

                                        <tr>
                                            <td style="vertical-align: middle">1</td>
                                            <td style="vertical-align: middle">John Doe</td>
                                            <td style="vertical-align: middle">Tag1, Tag2</td>
                                            <td style="vertical-align: middle">StudyFuel</td>
                                            <td style="vertical-align: middle">Bukit Beruang</td>
                                            <td style="vertical-align: middle">4.5</td>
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
        @include('admin.partners.create')
        @include('admin.partners.edit')
    @endsection

    @section('script')
        @vite(['resources/js/pages/datatable.init.js'])
    @endsection
