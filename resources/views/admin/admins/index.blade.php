@extends('layouts.vertical', ['title' => 'Responsive Table', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!-- Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Admin', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12 float-right p-3">
            <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <button type="button" class="btn btn-primary float-end" data-bs-toggle="modal"
                        data-bs-target="#create-modal">
                        Create Admin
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
                                            <th>Admin ID</th>
                                            <th>Admin Name</th>
                                            <th>Admin Email</th>
                                            {{-- <th>Phone</th> --}}
                                            <th>Role Name</th>
                                            <th>Created Date</th>
                                            <th>Last Modified</th>
                                            <th class="no-sort text-center" style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        @foreach ($admins as $admin)
                                            <tr class="w-100">
                                                <td style="vertical-align: middle">{{ $admin->id ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $admin->name ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $admin->email ?? '---' }}</td>
                                                {{-- <td style="vertical-align: middle">{{ $admin->phone ?? '---' }}</td> --}}
                                                <td style="vertical-align: middle">
                                                    {{ ucfirst($admin->role->role_name) ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $admin->created_at ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $admin->updated_at ?? '---' }}</td>
                                                <td style="vertical-align: middle; width: 10rem; display: block">
                                                    <div class="d-flex flex-wrap gap-2 justify-content-center">
                                                        @if ($admin->role_id != 1)
                                                            <button id="deleteButton" type="button"
                                                                class="btn btn-light p-1 deleteButton"
                                                                data-admin-id="{{ $admin->id }}"><i
                                                                    class=" ri-delete-bin-line"></i>
                                                            </button>
                                                            <button type="button" class="btn btn-light p-1 editform"
                                                                data-bs-toggle="modal" data-bs-target="#edit-modal"
                                                                data-admin-id="{{ $admin->id }}"
                                                                data-admin-name="{{ $admin->name }}"
                                                                data-admin-phone="{{ $admin->phone }}"
                                                                data-admin-email="{{ $admin->email }}"
                                                                data-admin-update-at="{{ $admin->updated_at }}">
                                                                <i class="ri-edit-2-line"></i>
                                                            </button>
                                                        @endif
                                                        <a class="btn btn-light p-1"
                                                            href="{{ URL::signedRoute('admin.show', ['admin' => $admin->id]) }}"><i
                                                                class=" ri-eye-line"></i> </a>
                                                        @if ($admin->role_id != 1)
                                                            <button id="resetButton" type="button"
                                                                class="btn btn-light p-1 resetButton"
                                                                data-admin-id="{{ $admin->id }}">
                                                                <i class="mdi mdi-lock-reset"></i>
                                                            </button>
                                                        @endif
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

    <!-- Our Modal Contents-->
    @section('modal')
        @include('admin.admins.create')
        @include('admin.admins.edit')
    @endsection

    @section('script')
        @vite(['resources/js/pages/datatable.init.js'])
    @endsection

    @push('script')
        <!--Edit part -->
        <script>
            $(document).on('click', '.editform', function(event) {
                var button = $(this);

                var adminId = button.attr('data-admin-id');
                var adminName = button.attr('data-admin-name');
                var adminPhone = button.attr('data-admin-phone');
                var adminEmail = button.attr('data-admin-email');
                var adminUpdateAt = button.attr('data-admin-update-at');

                $('#edit-modal').on('shown.bs.modal', function() {
                    var modal = $(this);

                    modal.find('#id').val(adminId);
                    modal.find('#name').val(adminName);
                    modal.find('#phone').val(adminPhone);
                    modal.find('#email').val(adminEmail);
                    modal.find("#modified").val(adminUpdateAt);

                    // Use Laravel Blade syntax to generate the URL
                    var actionUrl = "{{ route('admin.update', ['admin' => ':adminId']) }}";

                    // Replace the placeholder with the actual admin ID
                    actionUrl = actionUrl.replace(':adminId', adminId);

                    // Set the form action dynamically
                    $('#editForm').attr('action', actionUrl);
                });
            });
        </script>
    @endpush

    @push('script')
        <!--Delete part -->
        <script>
            let ajaxRequestDelete;

            // Attach a click event listener to the delete button
            document.querySelectorAll('.deleteButton').forEach(function(button) {
                button.addEventListener('click', function() {
                    var adminId = this.getAttribute('data-admin-id');

                    // Use Laravel Blade syntax to generate the URL
                    var actionUrl = "{{ route('admin.destroy', ['admin' => ':adminId']) }}";

                    // Replace the placeholder with the actual admin ID
                    actionUrl = actionUrl.replace(':adminId', adminId);

                    var url = actionUrl;

                    // Use SweetAlert2 to show a confirmation dialog
                    Swal.fire({
                        title: 'Are you sure?',
                        text: 'You can only restore this admin if you have Super Admin privileges!',
                        icon: 'warning',
                        showCancelButton: true,
                        confirmButtonColor: '#3085d6',
                        cancelButtonColor: '#d33',
                        confirmButtonText: 'Yes, delete it!'
                    }).then((result) => {
                        // If the user clicks 'Yes', perform the delete action
                        if (result.isConfirmed) {
                            Swal.fire({
                                title: 'Processing...',
                                text: 'Please wait while we are processing your request.',
                                showCloseButton: false,
                                showCancelButton: false,
                                showConfirmButton: false,
                                allowOutsideClick: false,
                                allowEscapeKey: false,
                                allowEnterKey: false,
                                timerProgressBar: true,
                                willOpen: () => {
                                    Swal.showLoading();
                                    // Make the AJAX request
                                    ajaxRequestDelete = $.ajax({
                                        url: url,
                                        method: 'DELETE',
                                        data: {
                                            _token: '{{ csrf_token() }}'
                                        },
                                        success: function(response) {
                                            // Close the loading Swal.fire
                                            Swal.close();

                                            if (response.error) {
                                                // Display an error SweetAlert2 notification
                                                Swal.fire({
                                                    icon: 'error',
                                                    title: 'Error!',
                                                    text: response
                                                        .error,
                                                    timer: 5000,
                                                    showCloseButton: true,
                                                });
                                            } else {
                                                // Display a success SweetAlert2 notification
                                                Swal.fire({
                                                    icon: 'success',
                                                    title: 'Success!',
                                                    text: response
                                                        .success,
                                                    timer: 5000,
                                                }).then((result) => {
                                                    // Reload the page
                                                    location.reload();
                                                });
                                            }

                                        },
                                        error: function(xhr, status, error) {
                                            // Close the loading Swal.fire
                                            Swal.close();

                                            // Handle error and show SweetAlert2 message with all error messages
                                            const errorMessages = xhr
                                                .responseJSON.errors;
                                            const formattedErrorMessages =
                                                errorMessages ? errorMessages
                                                .join('<br>') : 'Unknown error';
                                            Swal.fire({
                                                icon: 'error',
                                                title: 'Error!',
                                                html: formattedErrorMessages,
                                                timer: 5000,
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

    @push('script')
        <!--Reset Password part -->
        <script>
            let ajaxRequestReset;

            // Attach a click event listener to the reset button
            document.querySelectorAll('.resetButton').forEach(function(button) {
                button.addEventListener('click', function() {
                    var adminId = this.getAttribute('data-admin-id');

                    // Use Laravel Blade syntax to generate the URL
                    var actionUrl = "{{ route('admin.reset', ['admin' => ':adminId']) }}";

                    // Replace the placeholder with the actual admin ID
                    actionUrl = actionUrl.replace(':adminId', adminId);

                    var url = actionUrl;

                    // Use SweetAlert2 to show a confirmation dialog
                    Swal.fire({
                        title: 'Are you sure?',
                        text: 'You are about to reset the password for this account.',
                        icon: 'warning',
                        showCancelButton: true,
                        confirmButtonColor: '#3085d6',
                        cancelButtonColor: '#d33',
                        confirmButtonText: 'Yes, Reset it!'
                    }).then((result) => {
                        // If the user clicks 'Yes', perform the Reset action
                        if (result.isConfirmed) {
                            Swal.fire({
                                title: 'Processing...',
                                text: 'Please wait while we are processing your request.',
                                showCloseButton: false,
                                showCancelButton: false,
                                showConfirmButton: false,
                                allowOutsideClick: false,
                                allowEscapeKey: false,
                                allowEnterKey: false,
                                timerProgressBar: true,
                                willOpen: () => {
                                    Swal.showLoading();
                                    // Make the AJAX request
                                    ajaxRequestReset = $.ajax({
                                        url: url,
                                        method: 'POST',
                                        data: {
                                            _token: '{{ csrf_token() }}',
                                        },
                                        success: function(response) {
                                            // Close the loading Swal.fire
                                            Swal.close();

                                            // Check if the response contains an error
                                            if (response.error) {
                                                // Display an error SweetAlert2 notification
                                                Swal.fire({
                                                    icon: 'error',
                                                    title: 'Error!',
                                                    text: response
                                                        .error,
                                                    timer: 5000,
                                                    showCloseButton: true,
                                                });
                                            } else {
                                                // Display a success SweetAlert2 notification
                                                Swal.fire({
                                                    icon: 'success',
                                                    title: 'Success!',
                                                    text: response
                                                        .success,
                                                    timer: 5000,
                                                }).then((result) => {
                                                    // Reload the page
                                                    location.reload();
                                                });
                                            }
                                        },

                                        error: function(xhr, status, error) {
                                            // Close the loading Swal.fire
                                            Swal.close();

                                            // Handle error and show SweetAlert2 message with all error messages
                                            const errorMessages = xhr
                                                .responseJSON.errors;
                                            const formattedErrorMessages =
                                                errorMessages ? errorMessages
                                                .join('<br>') : 'Unknown error';
                                            Swal.fire({
                                                icon: 'error',
                                                title: 'Error!',
                                                html: formattedErrorMessages,
                                                timer: 5000,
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
