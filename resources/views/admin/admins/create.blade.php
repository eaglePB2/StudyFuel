<!-- Modal content -->
<div id="create-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo/adminfuel/logo-large-removebg-preview.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="{{ route('admin.store') }}" id="addForm" enctype="multipart/form-data">
                    @csrf

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="created" class="form-label">Created Date:</label>
                        <input type="text" id="created" name="created" class="form-control" value="{{ now() }}" disabled>
                    </div>

                    <!-- Name -->
                    <div class="mb-3">
                        <label for="name" class="form-label">Name:</label>
                        <input class="form-control" type="text" id="name" name="name" required placeholder="Michael Zenaty">
                    </div>

                    <!-- Phone -->
                    <div class="mb-3">
                        <label for="phone" class="form-label">Phone:</label>
                        <input class="form-control" type="tel" id="phone" name="phone" minlength="10" maxlength="11" required placeholder="1234567890">
                    </div>

                    <!-- Email -->
                    <div class="mb-3">
                        <label for="email" class="form-label">Email:</label>
                        <input class="form-control" type="email" id="email" name="email" required placeholder="john.doe@example.com">
                    </div>

                    <!-- Password -->
                    <div class="mb-3">
                        <label for="password" class="form-label">Password:</label>
                        <input class="form-control" type="text" id="password" name="password" required placeholder="StudyfuelAdmin123" value="StudyfuelAdmin123" disabled>
                    </div>

                    <!-- Role ID (Hidden field with default value, adjust the value accordingly) -->
                    <input type="hidden" id="role_id" name="role_id" value="2">

                    <!-- Image -->
                    <div class="mb-3">
                        <label for="image" class="form-label">Admin Image:</label>
                        <img id="admin_image_preview" src="{{ asset('images/default/profile_icon.png') }}" alt="preview image" style="max-width: 100px; max-height: 100px;" class="d-flex mx-auto mb-1">
                        <input class="form-control" type="file" id="admin_image" name="admin_image">
                        <small class="form-text text-dark">*Image size should not more than 2 MB</small>
                        <br><small class="form-text text-dark">*Square size image is more suitable.</small>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Create</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->

@push('script')
    <script>
        let ajaxRequestCreate;
        $(document).ready(function() {
            $('#addForm').on('submit', function(e) {

                e.preventDefault();
                // $.post(url, form, function(data) {

                // Get the form
                var form = new FormData();
                var url = $(this).attr('action');
                //debug
                //console.log(data);
                // });

                form.append('name', $('#name').val());
                form.append('phone', $('#phone').val());
                form.append('email', $('#email').val());
                form.append('password', $('#password').val());
                form.append('role_id', $('#role_id').val());
                form.append('admin_image', $('#admin_image')[0].files[0]);
                form.append('_token', '{{ csrf_token() }}');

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
                        ajaxRequestCreate = $.ajax({
                            type: 'POST',
                            url: url,
                            data: form,
                            processData: false, // Prevent jQuery from processing the data
                            contentType: false, // Prevent jQuery from setting contentType
                            dataType: 'json',
                            success: function(response) {
                                // Close the loading Swal.fire
                                Swal.close();

                                if (response.success) {
                                    // Display a success SweetAlert2 notification
                                    Swal.fire({
                                        icon: 'success',
                                        title: 'Success!',
                                        text: response.success,
                                        showCloseButton: true,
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
                                const formattedErrorMessages = errorMessages ?
                                    errorMessages.join('<br>') : 'Unknown error';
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
        admin_image.onchange = evt => {
            const [file] = admin_image.files
            if (file) {
                admin_image_preview.src = URL.createObjectURL(file)
            }
        }
    </script>
@endpush
