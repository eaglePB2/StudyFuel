@extends('layouts.vertical', ['title' => 'Members', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!-- Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Members', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12 float-right p-3">
            {{-- <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <button type="button" class="btn btn-primary float-end" data-bs-toggle="modal"
                        data-bs-target="#create-modal">
                        Create Member
                    </button>
                </div>
            </div> --}}
            <div class="card">
                <div class="card-body">
                    <div class="responsive-table-plugin">
                        <div class="table-rep-plugin">
                            <div class="table-responsive" data-pattern="priority-columns">
                                <table id="basic-datatable" class="table table-striped dt-responsive nowrap w-100">
                                    <thead>
                                        <tr>
                                            <th>ID</th>
                                            <th>Username</th>
                                            <th>Phone</th>
                                            <th>Email</th>
                                            <th>Bio</th>
                                            <th>Created Date</th>
                                            <th>Last Modified</th>
                                            <th style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>

                                    <tbody>
                                        @php
                                            $auth = Firebase::project('studyfuel')->auth();
                                            $usersAuth = $auth->listUsers();

                                            $firestore = app('firebase.firestore');
                                            $database = $firestore->database();

                                            // Fetch user data for all members in a single query
                                            $membersEmails = collect($members)
                                                ->pluck('email')
                                                ->toArray();
                                            $usersFirestore = $database->collection('Users')->documents($membersEmails);

                                            foreach ($members as $member) {
                                                $userEmail = $member->email;

                                                // Find the corresponding Firestore document based on the email
                                                $userFirestore = null;
                                                foreach ($usersFirestore as $document) {
                                                    $documentEmail = basename($document->name());
                                                    if ($documentEmail === $userEmail) {
                                                        $userFirestore = $document;
                                                        break; // Exit the loop after finding the document
                                                    }
                                                }

                                                if ($userFirestore) {
                                                    // Compare existing data with new data
                                                    $userData = $userFirestore->data();
                                                    $newPhone = $userData['mobile_number'] ?? null;
                                                    $newUsername = $userData['username'] ?? null;
                                                    $newBio = $userData['bio'] ?? "This user is lazy, didn't leave any bio...";

                                                    // Check if an update is needed
                                                    if ($member->phone !== $newPhone || $member->username !== $newUsername || $member->bio !== $newBio) {
                                                        // Update the user's information
                                                        $member->phone = $newPhone;
                                                        $member->username = $newUsername;
                                                        $member->bio = $newBio;

                                                        $member->update();
                                                    }
                                                }
                                            }
                                        @endphp


                                        @foreach ($members as $member)
                                            <tr class="w-100">
                                                <td style="vertical-align: middle">{{ $member->id ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $member->username ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $member->phone ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $member->email ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $member->bio ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $member->created_at ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $member->updated_at ?? '---' }}</td>
                                                <td style="vertical-align: middle; width: 10rem; display: block">
                                                    <div class="d-flex flex-wrap gap-2">
                                                        @if ($member->deleted_at == null)
                                                            <button type="button" class="btn btn-light p-1 deleteButton" data-member-id="{{ $member->id }}"><i class="mdi mdi-lock"></i>
                                                                <span class="d-none d-md-inline-block">Disactive</span></button>
                                                        @elseif($member->deleted_at != null)
                                                            <button id="restoreButton" type="button" class="btn btn-light p-1 restoreButton" data-member-id="{{ $member->id }}"><i class="mdi mdi-lock-open"></i>
                                                                <span class="d-none d-md-inline-block">Active</span></button>
                                                            </button>
                                                        @endif
                                                        {{-- Additional buttons as needed --}}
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
    </div>

    <!-- Our Modal Contents-->
    {{-- Include modals as needed --}}
@endsection

@section('script')
    @vite(['resources/js/pages/datatable.init.js'])
@endsection

@push('script')
    <!--Delete part -->
    <script>
        let ajaxRequestDelete;
        // Attach a click event listener to the delete button
        document.querySelectorAll('.deleteButton').forEach(function(button) {
            button.addEventListener('click', function() {
                var memberId = this.getAttribute('data-member-id');

                // Use Laravel Blade syntax to generate the URL
                var actionUrl = "{{ route('member.destroy', ['member' => ':memberId']) }}";

                // Replace the placeholder with the actual member ID
                actionUrl = actionUrl.replace(':memberId', memberId);

                var url = actionUrl;

                // Use SweetAlert2 to show a confirmation dialog
                Swal.fire({
                    title: 'Are you sure?',
                    text: 'You can only restore this member if you have Super Admin privileges!',
                    icon: 'warning',
                    showCancelButton: true,
                    confirmButtonColor: '#3085d6',
                    cancelButtonColor: '#d33',
                    confirmButtonText: 'Yes, delete it!'
                }).then((result) => {
                    // If the user clicks 'Yes', perform the delete action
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
                                ajaxRequestDelete = $.ajax({
                                    url: url,
                                    method: 'DELETE',
                                    data: {
                                        _token: '{{ csrf_token() }}'
                                    },
                                    success: function(response) {
                                        // Close the loading Swal.fire
                                        Swal.close();

                                        // console.log(response);
                                        // Display a success SweetAlert2 notification
                                        Swal.fire({
                                            icon: 'success',
                                            title: 'Success!',
                                            text: response
                                                .success,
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


@push('script')
    <!--Restore part -->
    <script>
        let ajaxRequestRestore;
        // Attach a click event listener to the restore button
        document.querySelectorAll('.restoreButton').forEach(function(button) {
            button.addEventListener('click', function() {
                var memberId = this.getAttribute('data-member-id');

                // Use Laravel Blade syntax to generate the URL
                var actionUrl = "{{ route('member.restore', ['member' => ':memberId']) }}";

                // Replace the placeholder with the actual member ID
                actionUrl = actionUrl.replace(':memberId', memberId);

                var url = actionUrl;

                // Use SweetAlert2 to show a confirmation dialog
                Swal.fire({
                    title: 'Are you sure?',
                    text: 'You will be able to restore this member!',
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
