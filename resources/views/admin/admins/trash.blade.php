@extends('layouts.vertical', ['title' => 'Admins Trashed', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!--Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Admin', 'page_title' => 'Trashed Admins List'])

    <div class="row">
        <div class="col-12">
            <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <a href="{{ route('admin.index') }}" class="btn btn-primary float-end">
                        Return to the Admin Page
                    </a>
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
                                            <th>Admin ID</th>
                                            <th>Admin Name</th>
                                            <th>Admin Email</th>
                                            <th>Phone</th>
                                            <th>Role Name</th>
                                            <th>Created Date</th>
                                            <th>Last Modified</th>
                                            <th>Deactivated Date</th>
                                            <th class="no-sort text-center" style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>


                                    <tbody>
                                        @foreach ($admins as $admin)
                                            <tr class="w-100">
                                                <td style="vertical-align: middle">{{ $admin->id ?? '---'}}</td>
                                                <td style="vertical-align: middle">{{ $admin->name ?? '---'}}</td>
                                                <td style="vertical-align: middle">{{ $admin->email ?? '---'}}</td>
                                                <td style="vertical-align: middle">{{ $admin->phone ?? '---'}}</td>
                                                <td style="vertical-align: middle">{{ ucfirst($admin->role->role_name) ?? '---'}}</td>
                                                <td style="vertical-align: middle">{{ $admin->created_at ?? '---'}}</td>
                                                <td style="vertical-align: middle">{{ $admin->updated_at ?? '---'}}</td>
                                                <td style="vertical-align: middle">{{ $admin->deleted_at ?? '---'}}</td>
                                                <td style="vertical-align: middle; ">
                                                    <div class="d-flex flex-wrap gap-2 justify-content-center">
                                                        <div data-bs-toggle="tooltip" title="Restore the Deactivated Admin account">
                                                        <button id="restoreButton" type="button"
                                                            class="btn btn-light p-1 restoreButton"
                                                            data-admin-id="{{ $admin->id }}"><i
                                                                class="ri-history-line"></i>
                                                            <span class="d-none d-md-inline-block">Restore</span></button>
                                                        </button>
                                                        </div>
                                                    </div>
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
        </div> <!-- end row -->
    @endsection


    @section('script')
        @vite(['resources/js/pages/datatable.init.js'])
    @endsection

    @push('script')
        <!--Restore part -->
        <script>
            let ajaxRequestRestore;
            // Attach a click event listener to the restore button
            document.querySelectorAll('.restoreButton').forEach(function(button) {
                button.addEventListener('click', function() {
                    var adminId = this.getAttribute('data-admin-id');

                    //debug
                    // console.log(adminId);

                    // Use Laravel Blade syntax to generate the URL
                    var actionUrl = "{{ route('admin.restore', ['admin' => ':adminId']) }}";

                    // Replace the placeholder with the actual partner ID
                    actionUrl = actionUrl.replace(':adminId', adminId);

                    var url = actionUrl;

                    //debug
                    // console.log(url);

                    // Use SweetAlert2 to show a confirmation dialog
                    Swal.fire({
                        title: 'Are you sure?',
                        text: 'You will be able to restore this partner!',
                        icon: 'warning',
                        showCancelButton: true,
                        confirmButtonColor: '#3085d6',
                        cancelButtonColor: '#d33',
                        confirmButtonText: 'Yes, Restore it!'
                    }).then((result) => {
                        // If the user clicks 'Yes', perform the restore action
                        if (result.isConfirmed) {
                            Swal.fire({
                                // icon: 'info',
                                title: 'Processing...',
                                text: 'Please wait while we are processing your request.',
                                showCloseButton: false,
                                showCancelButton: false,
                                showConfirmButton: false, // Hide the OK button
                                allowOutsideClick: false,
                                allowEscapeKey: false,
                                allowEnterKey: false,
                                timerProgressBar: true,
                                willOpen: () => {
                                    Swal.showLoading();
                                    // Make the AJAX request
                                    ajaxRequestRestore = $.ajax({
                                        url: url,
                                        method: 'GET',
                                        success: function(response) {
                                            // Close the loading Swal.fire
                                            Swal.close();

                                            Swal.fire({
                                                icon: 'success',
                                                title: 'Success!',
                                                text: response.success,
                                                timer: 30000,
                                            }).then((result) => {
                                                // Reload the page
                                                location.reload();
                                            });
                                        },
                                        error: function(xhr, status, error) {
                                            // Close the loading Swal.fire
                                            Swal.close();
                                            // Handle error and show SweetAlert2 message with all error messages
                                            const errorMessages = xhr
                                                .responseJSON.errors;
                                            // console.log(errorMessages);
                                            const formattedErrorMessages =
                                                errorMessages ? errorMessages
                                                .join('<br>') : 'Unknown error';
                                            Swal.fire({
                                                icon: 'error',
                                                title: 'Error!',
                                                html: formattedErrorMessages,
                                                timer: 30000,
                                                showCloseButton: true,
                                            });
                                        }
                                    });
                                }
                            });
                        }
                    });
                });
            });
        </script>
    @endpush
