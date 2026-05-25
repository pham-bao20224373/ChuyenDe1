export function ok<T>(data: T, message = 'Thành công') {
  return { success: true, message, data };
}
