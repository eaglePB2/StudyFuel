<!--Modal content -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo/adminfuel/logo-large-removebg-preview.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="" id="editForm" enctype="multipart/form-data">
                    @csrf
                    <!-- Name -->
                    <div class="mb-3">
                        <label for="name" class="form-label">Name:</label>
                        <input class="form-control" type="text" id="edit_name" name="edit_name" required placeholder="Michael Zenaty">
                    </div>

                    <!-- Phone -->
                    <div class="mb-3">
                        <label for="phone" class="form-label">Phone:</label>
                        <input class="form-control" type="tel" id="edit_phone" name="edit_phone" minlength="10" maxlength="11" required placeholder="1234567890">
                    </div>

                    <!-- Email -->
                    <div class="mb-3">
                        <label for="email" class="form-label">Email:</label>
                        <input class="form-control" type="email" id="edit_email" name="edit_email" required placeholder="john.doe@example.com">
                    </div>

                    <!-- Password -->
                    <div class="mb-3">
                        <label for="password" class="form-label">Password:</label>
                        <input class="form-control" type="text" id="edit_password" name="edit_password" required placeholder="StudyfuelAdmin123" value="StudyfuelAdmin123" disabled>
                    </div>

                    <!-- Role ID (Hidden field with default value, adjust the value accordingly) -->
                    <input type="hidden" id="edit_role_id" name="edit_role_id" value="2">

                    {{-- <!-- Role ID (Dropdown for selecting role) -->
                    <div class="mb-3">
                        <label for="role_id" class="form-label">Role:</label>
                        <select class="form-select" id="role_id" name="role_id" required>
                            <!-- Populate the dropdown options dynamically based on your roles -->
                            <option value="1">Role 1</option>
                            <option value="2">Role 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                    <!-- Image -->
                    <div class="mb-3">
                        <label for="image" class="form-label">Admin Image:</label>
                        <img id="edit_admin_image_preview" alt="preview image"
                        style="max-width: 100px; max-height: 100px;" class="d-flex mx-auto mb-1">
                        <input class="form-control" type="file" id="edit_admin_image" name="edit_admin_image">
                        <small class="form-text text-muted">*Image size should not more than 2 MB</small>
                        <br><small class="form-text text-muted">*Square size image is more suitable.</small>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="modified" class="form-label">Last Modified:</label>
                        <input type="text" id="modified" name="modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Update</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->

@push('script')
    <script>
        let ajaxRequestEdit;

        $(document).ready(function() {
            $('#editForm').on('submit', function(e) {
                e.preventDefault();

                // Get the form
                var editform = new FormData();
                var url = $(this).attr('action');
                // console.log(url);

                editform.append('name', $('#edit_name').val());
                editform.append('phone', $('#edit_phone').val());
                editform.append('email', $('#edit_email').val());
                editform.append('password', $('#edit_password').val());
                editform.append('role_id', $('#edit_role_id').val());
                if ($('#edit_admin_image')[0].files[0]) {
                    editform.append('admin_image', $('#edit_admin_image')[0].files[0]);
                }
                editform.append('_token', '{{ csrf_token() }}');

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
                        ajaxRequestEdit = $.ajax({
                            type: 'POST',
                            url: url,
                            data: editform,
                            processData: false, // Prevent jQuery from processing the data
                            contentType: false, // Prevent jQuery from setting contentType
                            dataType: 'json',
                            success: function(response) {
                                if (response.success) {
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

                                }
                            },
                            error: function(xhr, status, error) {
                                // Close the loading Swal.fire
                                Swal.close();

                                // Handle error and show SweetAlert2 message with all error messages
                                const errorMessages = xhr.responseJSON.errors;
                                const formattedErrorMessages =
                                    errorMessages ? errorMessages.join(
                                        '<br>') : 'Unknown error';
                                Swal.fire({
                                    icon: 'error',
                                    title: 'Error!',
                                    html: formattedErrorMessages,
                                    timer: 30000,
                                    showCloseButton: true,
                                });
                            }
                        });

                    },
                });
            });
        });
    </script>
@endpush

@push('script')
    <script>
        edit_admin_image.onchange = evt => {
            const [file] = edit_admin_image.files
            if (file) {
                edit_admin_image_preview.src = URL.createObjectURL(file)
            }
        }
    </script>
@endpush
