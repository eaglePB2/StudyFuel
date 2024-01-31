@extends('layouts.vertical', ['title' => 'Partners', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!--Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Partner', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12">
            <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <button type="button" class="btn btn-primary float-end" data-bs-toggle="modal" data-bs-target="#create-modal">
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
                                            <th>Partner Email</th>
                                            <th>Shop Name</th>
                                            <th>Shop Email</th>
                                            <th>Shop Phone</th>
                                            <th>Created Date</th>
                                            <th>Last Modified</th>
                                            <th class="no-sort text-center" style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>


                                    <tbody>
                                        @foreach ($partners as $partner)
                                            <tr class="w-100">
                                                <td style="vertical-align: middle">{{ $partner->id ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $partner->partner_name ?? '---' }}
                                                </td>
                                                <td style="vertical-align: middle">{{ $partner->email ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $partner->shop_name ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $partner->shop_email ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $partner->shop_phone ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $partner->created_at ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $partner->updated_at ?? '---' }}</td>
                                                <td style="vertical-align: middle;">
                                                    <div class="d-flex gap-2 justify-content-center">
                                                        <button id="deleteButton" type="button" class="btn btn-light p-1 deleteButton" data-partner-id="{{ $partner->id }}" data-bs-toggle="tooltip" title="Deactivate Partner Account"><i class=" ri-delete-bin-line"></i>
                                                        </button>

                                                        <div data-bs-toggle="tooltip" title="Edit Partner Account">
                                                            <button type="button" class="btn btn-light p-1 editform" data-bs-toggle="modal" data-bs-target="#edit-modal" data-partner-id="{{ $partner->id }}" data-partner-name="{{ $partner->partner_name }}" data-partner-tags="{{ $partner->tags }}" data-partner-shop-name="{{ $partner->shop_name }}" data-partner-phone="{{ $partner->phone }}" data-partner-email="{{ $partner->email }}" data-partner-shop-email="{{ $partner->shop_email }}" data-partner-shop-phone="{{ $partner->shop_phone }}" data-partner-address="{{ $partner->address }}" data-partner-update-at="{{ $partner->updated_at }}" data-partner-is-sunday = "{{ $partner->days[0]->is_sunday }}" data-partner-is-monday = "{{ $partner->days[0]->is_monday }}" data-partner-is-tuesday = "{{ $partner->days[0]->is_tuesday }}" data-partner-is-wednesday = "{{ $partner->days[0]->is_wednesday }}" data-partner-is-thursday = "{{ $partner->days[0]->is_thursday }}" data-partner-is-friday = "{{ $partner->days[0]->is_friday }}" data-partner-is-saturday = "{{ $partner->days[0]->is_saturday }}" data-partner-business-hours-start-time = "{{ $partner->businesshour[0]->start_time }}"
                                                                data-partner-business-hours-end-time = "{{ $partner->businesshour[0]->end_time }}" data-partner-rest-hours-start-time = "{{ $partner->resthour[0]->start_time }}" data-partner-rest-hours-end-time = "{{ $partner->resthour[0]->end_time }}" data-partner-image = "{{ $partner->avatar->ori_img ?? '-' }}">
                                                                <i class="ri-edit-2-line"></i>
                                                            </button>
                                                        </div>
                                                        <div data-bs-toggle="tooltip" title="View Partner Details">
                                                            <a class="btn btn-light p-1" href="{{ URL::signedRoute('partner.show', ['partner' => $partner->id]) }}"><i class=" ri-eye-line"></i> </a>
                                                        </div>
                                                        <div data-bs-toggle="tooltip" title="Reset the Password of Partner Account">
                                                            <button id="resetButton" type="button" class="btn btn-light p-1 resetButton" data-partner-id="{{ $partner->id }}">
                                                                <i class="mdi mdi-lock-reset"></i>
                                                            </button>
                                                        </div>
                                                        {{-- {{dd(URL::signedRoute('partner.show',['id' => $partner->id]))}} --}}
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

    @section('modal')
        @include('admin.partners.create')
        @include('admin.partners.edit')
    @endsection

    @section('script')
        @vite(['resources/js/pages/datatable.init.js'])
    @endsection

    @push('script')
        <!--Edit part -->
        <script>
            $(document).on('click', '.editform', function(event) {
                var button = $(this);

                var partnerId = button.attr('data-partner-id');
                var partnerEmail = button.attr('data-partner-email');
                var partnerName = button.attr('data-partner-name');
                var partnerTags = button.attr('data-partner-tags');
                var partnerPhone = button.attr('data-partner-phone');
                var partnerShopEmail = button.attr('data-partner-shop-email');
                var partnerShopName = button.attr('data-partner-shop-name');
                var partnerShopPhone = button.attr('data-partner-shop-phone');
                var partnerAddress = button.attr('data-partner-address');
                var partnerUpdateAt = button.attr('data-partner-update-at');
                var partnerIsSunday = button.attr('data-partner-is-sunday');
                var partnerIsMonday = button.attr('data-partner-is-monday');
                var partnerIsTuesday = button.attr('data-partner-is-tuesday');
                var partnerIsWednesday = button.attr('data-partner-is-wednesday');
                var partnerIsThursday = button.attr('data-partner-is-thursday');
                var partnerIsFriday = button.attr('data-partner-is-friday');
                var partnerIsSaturday = button.attr('data-partner-is-saturday');
                var partnerBusinessHoursStartTime = button.attr('data-partner-business-hours-start-time');
                var partnerBusinessHoursEndTime = button.attr('data-partner-business-hours-end-time');
                var partnerRestHoursStartTime = button.attr('data-partner-rest-hours-start-time');
                var partnerRestHoursEndTime = button.attr('data-partner-rest-hours-end-time');
                var partnerImage = button.attr('data-partner-image');


                $('#edit-modal').on('shown.bs.modal', function() {

                    var modal = $(this);

                    modal.find('#id').val(partnerId);
                    modal.find('#edit_email').val(partnerEmail);
                    modal.find('#edit_partner_name').val(partnerName);
                    modal.find('#edit_phone').val(partnerPhone);
                    modal.find('#edit_shop_email').val(partnerShopEmail);
                    modal.find('#edit_shop_name').val(partnerShopName);
                    modal.find('#edit_shop_phone').val(partnerShopPhone);
                    modal.find('#edit_address').val(partnerAddress);
                    modal.find("#modified").val(partnerUpdateAt);
                    modal.find("#edit_is_sunday").prop('checked', partnerIsSunday == 1 ? true : false);
                    modal.find("#edit_is_monday").prop('checked', partnerIsMonday == 1 ? true : false);
                    modal.find("#edit_is_tuesday").prop('checked', partnerIsTuesday == 1 ? true : false);
                    modal.find("#edit_is_wednesday").prop('checked', partnerIsWednesday == 1 ? true : false);
                    modal.find("#edit_is_thursday").prop('checked', partnerIsThursday == 1 ? true : false);
                    modal.find("#edit_is_friday").prop('checked', partnerIsFriday == 1 ? true : false);
                    modal.find("#edit_is_saturday").prop('checked', partnerIsSaturday == 1 ? true : false);
                    modal.find("#edit_business_start_time").val(partnerBusinessHoursStartTime);
                    modal.find("#edit_business_end_time").val(partnerBusinessHoursEndTime);
                    modal.find("#edit_rest_start_time").val(partnerRestHoursStartTime);
                    modal.find("#edit_rest_end_time").val(partnerRestHoursEndTime);
                    modal.find("#edit_partner_image_preview").attr('src', partnerImage);

                    // Use Laravel Blade syntax to generate the URL
                    var actionUrl = "{{ route('partner.update', ['partner' => ':partnerId']) }}";

                    // Replace the placeholder with the actual partner ID
                    actionUrl = actionUrl.replace(':partnerId', partnerId);

                    // Set the form action dynamically
                    $('#editForm').attr('action', actionUrl);
                });

                // Clear existing tags and add tags from the partner data
                arrEdit = []; // Clear the array
                counterEdit = 0;
                tagsContainerEdit.innerHTML = ''; // Clear existing tags
                partnerTags.split(',').forEach((tag, index) => {
                    createInitTag(tag.trim(), index);
                    arrEdit.push(tag);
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
                    var partnerId = this.getAttribute('data-partner-id');

                    //debug
                    // console.log(partnerId);

                    // Use Laravel Blade syntax to generate the URL
                    var actionUrl = "{{ route('partner.destroy', ['partner' => ':partnerId']) }}";

                    // Replace the placeholder with the actual partner ID
                    actionUrl = actionUrl.replace(':partnerId', partnerId);

                    var url = actionUrl;

                    // Use SweetAlert2 to show a confirmation dialog
                    Swal.fire({
                        title: 'Are you sure?',
                        text: 'You can only restore this partner if you have Super Admin privileges!',
                        icon: 'warning',
                        showCancelButton: true,
                        confirmButtonColor: '#3085d6',
                        cancelButtonColor: '#d33',
                        confirmButtonText: 'Yes, Deactivate it!'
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
        @vite(['resources/js/pages/form-advanced.init.js'])
    @endpush

    @push('script')
        <!--Reset Password part -->
        <script>
            let ajaxRequestReset;

            // Attach a click event listener to the reset button
            document.querySelectorAll('.resetButton').forEach(function(button) {
                button.addEventListener('click', function() {
                    var partnerId = this.getAttribute('data-partner-id');

                    // Use Laravel Blade syntax to generate the URL
                    var actionUrl = "{{ route('partner.reset', ['partner' => ':partnerId']) }}";

                    // Replace the placeholder with the actual partner ID
                    actionUrl = actionUrl.replace(':partnerId', partnerId);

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
